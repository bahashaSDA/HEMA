-- =============================================================================
-- Hema · Sprint 1 · Audit trail (AUD-01)
--
-- A generic trigger writes table, row id, action, old JSON, new JSON, the user,
-- the time, the request id, IP and user agent for every insert, update and
-- delete on every business table.
--
-- Tamper evidence: each row stores sha256(previous row's hash + this row), so
-- editing or removing any row breaks the chain. public.verify_audit_chain()
-- recomputes it. On top of that, no role at all (including service_role and
-- the app's super admin) can UPDATE, DELETE or TRUNCATE audit_log: a trigger
-- refuses it regardless of grants.
-- =============================================================================

create table public.audit_log (
  id             bigint generated always as identity primary key,
  org_id         uuid,
  table_name     text not null,
  row_id         text,
  action         text not null check (action in ('INSERT', 'UPDATE', 'DELETE')),
  old_data       jsonb,
  new_data       jsonb,
  changed_fields text[],
  user_id        uuid,
  db_role        text not null,
  request_id     text,
  client_ip      text,
  user_agent     text,
  created_at     timestamptz not null,
  prev_hash      text,
  hash           text not null
);
create index audit_log_org_idx   on public.audit_log(org_id, created_at desc);
create index audit_log_table_idx on public.audit_log(table_name, row_id);
create index audit_log_user_idx  on public.audit_log(user_id, created_at desc);

-- The canonical text that a row's hash is computed over. jsonb::text is
-- normalized by Postgres, so recomputing later gives the same bytes.
create or replace function private.audit_hash(
  p_prev text, p_table text, p_row text, p_action text,
  p_old jsonb, p_new jsonb, p_user uuid, p_at timestamptz
) returns text language sql immutable set search_path = '' as $$
  select encode(
    extensions.digest(
      concat_ws('|', coalesce(p_prev, 'GENESIS'), p_table, coalesce(p_row, ''), p_action,
                coalesce(p_old::text, ''), coalesce(p_new::text, ''),
                coalesce(p_user::text, ''), to_char(p_at at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US')),
      'sha256'),
    'hex');
$$;

create or replace function private.audit_row()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_old     jsonb := case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end;
  v_new     jsonb := case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end;
  v_row     jsonb := coalesce(v_new, v_old);
  v_changed text[];
  v_headers jsonb;
  v_prev    text;
  v_at      timestamptz := clock_timestamp();
  v_user    uuid := auth.uid();
  v_org     uuid;
begin
  if tg_op = 'UPDATE' then
    select array_agg(k order by k) into v_changed
    from jsonb_object_keys(v_new) k
    where v_new->k is distinct from v_old->k and k <> 'updated_at';
    -- Nothing but the timestamp changed: not worth a row.
    if v_changed is null then return null; end if;
  end if;

  begin
    v_headers := nullif(current_setting('request.headers', true), '')::jsonb;
  exception when others then
    v_headers := null;
  end;

  begin
    v_org := (v_row->>'org_id')::uuid;
  exception when others then
    v_org := null;
  end;

  -- Serialize writers so the hash chain has a single, well-defined order.
  perform pg_advisory_xact_lock(hashtext('hema.audit_log'));
  select a.hash into v_prev from public.audit_log a order by a.id desc limit 1;

  insert into public.audit_log (
    org_id, table_name, row_id, action, old_data, new_data, changed_fields,
    user_id, db_role, request_id, client_ip, user_agent, created_at, prev_hash, hash
  ) values (
    v_org, tg_table_name, v_row->>'id', tg_op, v_old, v_new, v_changed,
    -- Inside SECURITY DEFINER current_user is the owner; the SET ROLE value is the caller.
    v_user, coalesce(nullif(current_setting('role', true), 'none'), session_user),
    left(coalesce(v_headers->>'x-request-id', txid_current()::text), 100),
    left(split_part(coalesce(v_headers->>'x-forwarded-for', ''), ',', 1), 64),
    left(v_headers->>'user-agent', 300),
    v_at, v_prev,
    private.audit_hash(v_prev, tg_table_name, v_row->>'id', tg_op, v_old, v_new, v_user, v_at)
  );
  return null;
end $$;

-- No updates, deletes or truncates. Ever. Not even for service_role.
create or replace function private.audit_log_immutable()
returns trigger language plpgsql set search_path = '' as $$
begin
  raise exception 'audit_log is append-only' using errcode = 'insufficient_privilege';
end $$;

create trigger audit_log_no_update_delete
  before update or delete on public.audit_log
  for each row execute function private.audit_log_immutable();
create trigger audit_log_no_truncate
  before truncate on public.audit_log
  for each statement execute function private.audit_log_immutable();

-- Attach the audit trigger to a table. Every migration that creates a business
-- table must call this (a database test fails if one is missing).
create or replace function private.enable_audit(p_table regclass)
returns void language plpgsql set search_path = '' as $$
begin
  execute format(
    'create trigger audit_row after insert or update or delete on %s
       for each row execute function private.audit_row()', p_table);
end $$;

select private.enable_audit('public.organizations');
select private.enable_audit('public.departments');
select private.enable_audit('public.profiles');
select private.enable_audit('public.role_assignments');
select private.enable_audit('public.households');
select private.enable_audit('public.members');

-- Recompute the chain. Returns ok = false and the first broken id if anyone
-- has tampered with the table outside the app (e.g. as a database superuser).
create or replace function public.verify_audit_chain()
returns table (ok boolean, rows_checked bigint, first_bad_id bigint)
language plpgsql stable security definer set search_path = '' as $$
declare
  r        record;
  v_prev   text := null;
  v_count  bigint := 0;
begin
  if not (private.is_super_admin()
          or exists (select 1 from private.active_roles() a where a.role = 'auditor')
          or current_user in ('postgres', 'service_role')) then
    raise exception 'Only auditors and the super admin can verify the audit chain'
      using errcode = 'insufficient_privilege';
  end if;

  for r in select * from public.audit_log order by id loop
    v_count := v_count + 1;
    if r.prev_hash is distinct from v_prev
       or r.hash <> private.audit_hash(r.prev_hash, r.table_name, r.row_id, r.action,
                                       r.old_data, r.new_data, r.user_id, r.created_at) then
      return query select false, v_count, r.id;
      return;
    end if;
    v_prev := r.hash;
  end loop;
  return query select true, v_count, null::bigint;
end $$;

revoke all on function public.verify_audit_chain() from public, anon;
grant execute on function public.verify_audit_chain() to authenticated;
revoke all on function private.audit_row(), private.audit_log_immutable(),
  private.enable_audit(regclass), private.audit_hash(text, text, text, text, jsonb, jsonb, uuid, timestamptz)
  from public, anon, authenticated;
