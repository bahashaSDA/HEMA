-- =============================================================================
-- Hema · Sprint 1 · Row level security helpers
--
-- All helpers are SECURITY DEFINER (so they can read role_assignments without
-- recursing through its own RLS), STABLE, and pinned to an empty search_path
-- so no caller can hijack a name. They live in `private`, which PostgREST never
-- exposes, so they can be used inside policies but not called over the API.
--
-- "Own level and below, never sideways": a role held at org A covers A and every
-- organization under A, and nothing else.
-- =============================================================================

-- Is a a strict ancestor of b?
create or replace function private.is_ancestor(a uuid, b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from public.organizations pa
    join public.organizations pb on pb.id = b
    where pa.id = a and pa.id <> pb.id and starts_with(pb.path, pa.path)
  );
$$;

-- Is a the same as, or an ancestor of, b?
create or replace function private.covers(a uuid, b uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select a = b or private.is_ancestor(a, b);
$$;

-- Active role assignments of the signed-in user.
create or replace function private.active_roles()
returns table (org_id uuid, role public.app_role, department text, org_path text)
language sql stable security definer set search_path = '' as $$
  select ra.org_id, ra.role, ra.department, o.path
  from public.role_assignments ra
  join public.organizations o on o.id = ra.org_id
  where ra.user_id = (select auth.uid())
    and ra.term_start <= current_date
    and (ra.term_end is null or ra.term_end >= current_date);
$$;

-- Organizations where the user holds `role` (any role when null). Only the
-- organizations the role is held at, not their descendants.
create or replace function private.user_org_ids(p_role public.app_role default null)
returns setof uuid language sql stable security definer set search_path = '' as $$
  select distinct r.org_id from private.active_roles() r
  where p_role is null or r.role = p_role;
$$;

-- Does the user hold `p_role` at p_org or at any ancestor of p_org?
create or replace function private.has_role(p_org uuid, p_role public.app_role)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from private.active_roles() r
    join public.organizations t on t.id = p_org
    where r.role = p_role and starts_with(t.path, r.org_path)
  );
$$;

-- Does the user hold any of `p_roles` at p_org or at any ancestor of p_org?
create or replace function private.has_any_role(p_org uuid, p_roles public.app_role[])
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from private.active_roles() r
    join public.organizations t on t.id = p_org
    where r.role = any (p_roles) and starts_with(t.path, r.org_path)
  );
$$;

create or replace function private.is_super_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from private.active_roles() r where r.role = 'super_admin');
$$;

-- Roles that may read a church's member register (not giving — that is FIN).
-- Super admin is deliberately absent: the catalog says platform owners do not
-- see private member content by default.
create or replace function private.can_read_register(p_org uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_any_role(
    p_org,
    array['clerk', 'pastor', 'elder', 'field_admin', 'field_director', 'auditor']::public.app_role[]
  );
$$;

create or replace function private.can_write_register(p_org uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.has_any_role(p_org, array['clerk', 'field_admin']::public.app_role[]);
$$;

-- Can the signed-in user grant `p_role` at `p_org`? Nobody can grant to
-- themselves (checked in the policy), and each grantor only grants downward.
create or replace function private.can_assign(p_org uuid, p_role public.app_role)
returns boolean language sql stable security definer set search_path = '' as $$
  select case
    when private.is_super_admin() then true
    -- Field admins run their field but cannot mint other admins or auditors.
    when private.has_role(p_org, 'field_admin')
      then p_role not in ('super_admin', 'field_admin', 'auditor')
    -- Pastors appoint church officers in their district.
    when private.has_role(p_org, 'pastor')
      then p_role in ('member', 'department_leader', 'choir_leader', 'youth_director',
                      'elder', 'deacon', 'clerk', 'treasurer')
    -- Clerks admit members to their own church.
    when private.has_role(p_org, 'clerk') then p_role = 'member'
    else false
  end;
$$;

-- Who may read the audit trail for an organization's records.
create or replace function private.can_read_audit(p_org uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select private.is_super_admin()
      or (p_org is not null and private.has_any_role(p_org, array['auditor', 'field_admin']::public.app_role[]));
$$;

-- Lock every helper down, then grant only what the policies need.
revoke all on all functions in schema private from public, anon, authenticated;
grant execute on function
  private.is_ancestor(uuid, uuid),
  private.covers(uuid, uuid),
  private.active_roles(),
  private.user_org_ids(public.app_role),
  private.has_role(uuid, public.app_role),
  private.has_any_role(uuid, public.app_role[]),
  private.is_super_admin(),
  private.can_read_register(uuid),
  private.can_write_register(uuid),
  private.can_assign(uuid, public.app_role),
  private.can_read_audit(uuid)
to authenticated;
-- Visitors (anon) only need the ancestry helpers for public content later on.
grant execute on function private.is_ancestor(uuid, uuid), private.covers(uuid, uuid) to anon;
