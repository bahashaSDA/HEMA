-- =============================================================================
-- Hema · Sprint 1 · Grants and row level security policies
--
-- Two locks on every table:
--   1. GRANTs: anon/authenticated only get the verbs (and, for updates, the
--      columns) they could ever legitimately use. No DELETE anywhere in Sprint 1
--      — records are ended or archived, never erased.
--   2. RLS policies decide which rows.
-- =============================================================================

-- Start from nothing.
revoke all on public.organizations, public.departments, public.profiles,
  public.role_assignments, public.households, public.members, public.audit_log
  from anon, authenticated;

alter table public.organizations    enable row level security;
alter table public.departments      enable row level security;
alter table public.profiles         enable row level security;
alter table public.role_assignments enable row level security;
alter table public.households       enable row level security;
alter table public.members          enable row level security;
alter table public.audit_log        enable row level security;

-- -----------------------------------------------------------------------------
-- organizations — the public church directory. Anyone may read; only the
-- super admin (anywhere) or a field admin (under their field) may add or edit.
-- -----------------------------------------------------------------------------
grant select on public.organizations to anon, authenticated;
grant insert (parent_id, type, name, code, latitude, longitude, phone, service_times, timezone)
  on public.organizations to authenticated;
grant update (name, code, latitude, longitude, phone, service_times, timezone)
  on public.organizations to authenticated;

create policy organizations_read on public.organizations
  for select to anon, authenticated using (true);

create policy organizations_insert on public.organizations
  for insert to authenticated
  with check (
    private.is_super_admin()
    or (parent_id is not null and type in ('district', 'church', 'company')
        and private.has_role(parent_id, 'field_admin'))
  );

create policy organizations_update on public.organizations
  for update to authenticated
  using (private.is_super_admin() or (type <> 'union' and private.has_role(id, 'field_admin')))
  with check (private.is_super_admin() or (type <> 'union' and private.has_role(id, 'field_admin')));

-- -----------------------------------------------------------------------------
-- departments — a global catalog everybody reads; only the super admin edits.
-- -----------------------------------------------------------------------------
grant select on public.departments to anon, authenticated;
grant insert (org_id, code, name_en, name_sw), update (name_en, name_sw)
  on public.departments to authenticated;

create policy departments_read on public.departments
  for select to anon, authenticated using (true);
create policy departments_insert on public.departments
  for insert to authenticated with check (private.is_super_admin());
create policy departments_update on public.departments
  for update to authenticated
  using (private.is_super_admin()) with check (private.is_super_admin());

-- -----------------------------------------------------------------------------
-- profiles — you see yourself; officers who keep the register see the people
-- of churches under them; the super admin sees account names to assign roles.
-- You may edit only your own name, phone, language and avatar, and pick a home
-- church once (later moves go through the transfer workflow).
-- -----------------------------------------------------------------------------
grant select on public.profiles to authenticated;
grant update (full_name, phone, language, home_org_id, avatar_url) on public.profiles to authenticated;

create policy profiles_read on public.profiles
  for select to authenticated
  using (
    id = (select auth.uid())
    or (home_org_id is not null and private.can_read_register(home_org_id))
    or private.is_super_admin()
  );

create policy profiles_update_self on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create or replace function private.profiles_guard()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.home_org_id is distinct from old.home_org_id and current_user = 'authenticated' then
    if old.home_org_id is not null then
      raise exception 'Your home church changes through a transfer, not by editing your profile'
        using errcode = 'insufficient_privilege';
    end if;
    if not exists (select 1 from public.organizations o
                   where o.id = new.home_org_id and o.type in ('church', 'company')) then
      raise exception 'Home church must be a church or company' using errcode = 'check_violation';
    end if;
  end if;
  return new;
end $$;

create trigger profiles_guard
  before update on public.profiles
  for each row execute function private.profiles_guard();

-- -----------------------------------------------------------------------------
-- role_assignments — you see your own roles; leaders see roles under them.
-- Granting follows private.can_assign() and nobody can grant or change their
-- own roles (segregation of duties). Only term_end and note can be edited, so
-- the way to remove a role is to end its term.
-- -----------------------------------------------------------------------------
grant select on public.role_assignments to authenticated;
grant insert (user_id, org_id, role, department, term_start, term_end, note)
  on public.role_assignments to authenticated;
grant update (term_end, note) on public.role_assignments to authenticated;

create policy role_assignments_read on public.role_assignments
  for select to authenticated
  using (
    user_id = (select auth.uid())
    or private.is_super_admin()
    or private.has_any_role(org_id, array['field_admin', 'pastor', 'clerk', 'auditor']::public.app_role[])
  );

create policy role_assignments_insert on public.role_assignments
  for insert to authenticated
  with check (user_id <> (select auth.uid()) and private.can_assign(org_id, role));

create policy role_assignments_update on public.role_assignments
  for update to authenticated
  using (user_id <> (select auth.uid()) and private.can_assign(org_id, role))
  with check (user_id <> (select auth.uid()) and private.can_assign(org_id, role));

-- -----------------------------------------------------------------------------
-- households and members — the church register. Read by the clerk, pastor,
-- elders, field officers and auditors over that church; written by the clerk
-- (or a field admin). A member always sees their own register entry.
-- -----------------------------------------------------------------------------
grant select on public.households, public.members to authenticated;
grant insert (org_id, name, area), update (name, area) on public.households to authenticated;
grant insert (org_id, household_id, profile_id, full_name, gender, date_of_birth, phone, email,
              status, baptism_date, joined_on, joined_by)
  on public.members to authenticated;
grant update (household_id, profile_id, full_name, gender, date_of_birth, phone, email,
              status, baptism_date, joined_on, joined_by)
  on public.members to authenticated;

create policy households_read on public.households
  for select to authenticated using (private.can_read_register(org_id));
create policy households_insert on public.households
  for insert to authenticated with check (private.can_write_register(org_id));
create policy households_update on public.households
  for update to authenticated
  using (private.can_write_register(org_id)) with check (private.can_write_register(org_id));

create policy members_read on public.members
  for select to authenticated
  using (profile_id = (select auth.uid()) or private.can_read_register(org_id));
create policy members_insert on public.members
  for insert to authenticated with check (private.can_write_register(org_id));
create policy members_update on public.members
  for update to authenticated
  using (private.can_write_register(org_id)) with check (private.can_write_register(org_id));

-- -----------------------------------------------------------------------------
-- audit_log — read-only, and only for auditors, field admins (their scope) and
-- the super admin. Nobody inserts directly: only the audit trigger writes.
-- -----------------------------------------------------------------------------
grant select on public.audit_log to authenticated;

create policy audit_log_read on public.audit_log
  for select to authenticated using (private.can_read_audit(org_id));

revoke all on function private.profiles_guard() from public, anon, authenticated;
