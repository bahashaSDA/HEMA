-- =============================================================================
-- Hema · Sprint 1 · Foundation
-- Organization tree, departments, profiles, role assignments, households and
-- the member register.
--
-- Security model (see SECURITY.md):
--   * Every table carries org_id and has row level security switched on.
--   * Nothing is granted to anon/authenticated by default; each table's grants
--     are spelled out in 20261201000400_policies.sql.
--   * Helper functions live in the `private` schema, which the API never exposes.
-- =============================================================================

create extension if not exists pgcrypto with schema extensions;

-- -----------------------------------------------------------------------------
-- private schema: helpers callable from RLS policies, never through the API.
-- -----------------------------------------------------------------------------
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to anon, authenticated, service_role;

-- New functions must be granted explicitly; nobody gets EXECUTE by default.
alter default privileges in schema public  revoke execute on functions from public, anon, authenticated;
alter default privileges in schema private revoke execute on functions from public, anon, authenticated;
-- New tables in public get no grants until a migration grants them.
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke all on sequences from anon, authenticated;

-- -----------------------------------------------------------------------------
-- Enums
-- -----------------------------------------------------------------------------
create type public.org_type as enum ('union', 'field', 'district', 'church', 'company');

create type public.app_role as enum (
  'visitor', 'member', 'department_leader', 'choir_leader', 'youth_director',
  'elder', 'deacon', 'clerk', 'treasurer', 'literature_evangelist', 'pastor',
  'field_director', 'field_admin', 'auditor', 'super_admin'
);

create type public.membership_status as enum (
  'member', 'interest', 'transferred_out', 'deceased', 'removed'
);

-- -----------------------------------------------------------------------------
-- Generic updated_at trigger
-- -----------------------------------------------------------------------------
create or replace function private.touch_updated_at()
returns trigger language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end $$;

-- -----------------------------------------------------------------------------
-- organizations: union → field → district → church | company
-- `path` is a materialized list of ancestor ids ("/<union>/<field>/.../<self>/")
-- so "is A an ancestor of B" is a single prefix check.
-- -----------------------------------------------------------------------------
create table public.organizations (
  id            uuid primary key default gen_random_uuid(),
  org_id        uuid generated always as (id) stored,
  parent_id     uuid references public.organizations(id) on delete restrict,
  type          public.org_type not null,
  name          text not null check (char_length(name) between 2 and 120),
  code          text not null unique check (code ~ '^[A-Z0-9-]{2,24}$'),
  path          text not null default '',
  latitude      numeric(9,6) check (latitude between -90 and 90),
  longitude     numeric(9,6) check (longitude between -180 and 180),
  phone         text check (phone is null or phone ~ '^\+?[0-9 ]{7,20}$'),
  service_times jsonb not null default '{}'::jsonb,
  timezone      text not null default 'Africa/Nairobi',
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index organizations_parent_idx on public.organizations(parent_id);
create index organizations_path_idx   on public.organizations(path text_pattern_ops);

-- Enforce the shape of the tree and keep `path` correct. Moving an org to a new
-- parent is not allowed in the demo (it would silently change who can see what).
create or replace function private.organizations_tree_guard()
returns trigger language plpgsql set search_path = '' as $$
declare
  parent_type public.org_type;
  parent_path text;
begin
  if tg_op = 'UPDATE' then
    if new.parent_id is distinct from old.parent_id or new.type <> old.type then
      raise exception 'Moving an organization or changing its type is not allowed'
        using errcode = 'check_violation';
    end if;
    new.path := old.path;
    return new;
  end if;

  if new.parent_id is null then
    if new.type <> 'union' then
      raise exception 'Only a union can sit at the top of the tree' using errcode = 'check_violation';
    end if;
    new.path := '/' || new.id::text || '/';
    return new;
  end if;

  select o.type, o.path into parent_type, parent_path
  from public.organizations o where o.id = new.parent_id;

  if not (
       (new.type = 'field'    and parent_type = 'union')
    or (new.type = 'district' and parent_type = 'field')
    or (new.type in ('church', 'company') and parent_type = 'district')
  ) then
    raise exception 'A % cannot sit under a %', new.type, parent_type using errcode = 'check_violation';
  end if;

  new.path := parent_path || new.id::text || '/';
  return new;
end $$;

create trigger organizations_tree_guard
  before insert or update on public.organizations
  for each row execute function private.organizations_tree_guard();
create trigger organizations_touch
  before update on public.organizations
  for each row execute function private.touch_updated_at();

-- -----------------------------------------------------------------------------
-- departments: a global catalog (org_id null = applies everywhere)
-- -----------------------------------------------------------------------------
create table public.departments (
  id         uuid primary key default gen_random_uuid(),
  org_id     uuid references public.organizations(id) on delete restrict,
  code       text not null unique check (code ~ '^[a-z_]{2,40}$'),
  name_en    text not null,
  name_sw    text not null,
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- profiles: one row per auth user, created by trigger on sign-up.
-- -----------------------------------------------------------------------------
create table public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  full_name   text not null default '' check (char_length(full_name) <= 120),
  phone       text check (phone is null or phone ~ '^\+?[0-9 ]{7,20}$'),
  language    text not null default 'en' check (language in ('en', 'sw')),
  home_org_id uuid references public.organizations(id) on delete set null,
  org_id      uuid generated always as (home_org_id) stored,
  avatar_url  text check (avatar_url is null or avatar_url ~ '^https://'),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index profiles_home_org_idx on public.profiles(home_org_id);

create trigger profiles_touch
  before update on public.profiles
  for each row execute function private.touch_updated_at();

-- Create the profile when someone signs up. Only safe, user-chosen fields are
-- copied from metadata; the home church is validated to be a church/company.
create or replace function private.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  wanted_org uuid;
  wanted_lang text;
begin
  begin
    wanted_org := nullif(new.raw_user_meta_data->>'home_org_id', '')::uuid;
  exception when others then
    wanted_org := null;
  end;
  if wanted_org is not null and not exists (
    select 1 from public.organizations o
    where o.id = wanted_org and o.type in ('church', 'company')
  ) then
    wanted_org := null;
  end if;

  wanted_lang := coalesce(new.raw_user_meta_data->>'language', 'en');
  if wanted_lang not in ('en', 'sw') then wanted_lang := 'en'; end if;

  insert into public.profiles (id, full_name, language, home_org_id)
  values (
    new.id,
    left(coalesce(new.raw_user_meta_data->>'full_name', ''), 120),
    wanted_lang,
    wanted_org
  );
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- -----------------------------------------------------------------------------
-- role_assignments: who holds which role, where, and for how long.
-- A role is active only between term_start and term_end (inclusive), so access
-- ends automatically — no job has to run for it to stop working.
-- -----------------------------------------------------------------------------
create table public.role_assignments (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references public.profiles(id) on delete cascade,
  org_id      uuid not null references public.organizations(id) on delete restrict,
  role        public.app_role not null,
  department  text references public.departments(code) on delete restrict,
  term_start  date not null default current_date,
  term_end    date,
  assigned_by uuid references public.profiles(id) on delete set null,
  note        text check (note is null or char_length(note) <= 500),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  check (term_end is null or term_end >= term_start),
  check (role <> 'department_leader' or department is not null)
);
create index role_assignments_user_idx on public.role_assignments(user_id);
create index role_assignments_org_idx  on public.role_assignments(org_id);
create unique index role_assignments_one_open_term
  on public.role_assignments(user_id, org_id, role, coalesce(department, ''))
  where term_end is null;

create trigger role_assignments_touch
  before update on public.role_assignments
  for each row execute function private.touch_updated_at();

-- Each role only makes sense at certain levels of the tree.
create or replace function private.role_assignments_guard()
returns trigger language plpgsql set search_path = '' as $$
declare
  t public.org_type;
begin
  if tg_op = 'UPDATE' then
    -- Only the term and note may change; anything else is a new assignment.
    if new.user_id <> old.user_id or new.org_id <> old.org_id or new.role <> old.role
       or new.department is distinct from old.department or new.term_start <> old.term_start
       or new.assigned_by is distinct from old.assigned_by then
      raise exception 'Only term_end and note can change on a role assignment; end it and create a new one'
        using errcode = 'check_violation';
    end if;
    return new;
  end if;

  select o.type into t from public.organizations o where o.id = new.org_id;
  if not (
       (new.role = 'super_admin' and t = 'union')
    or (new.role in ('field_admin', 'field_director', 'auditor') and t in ('union', 'field'))
    or (new.role = 'pastor' and t in ('district', 'church', 'company'))
    or (new.role = 'literature_evangelist' and t in ('field', 'district'))
    or (new.role in ('member', 'visitor', 'department_leader', 'choir_leader', 'youth_director',
                     'elder', 'deacon', 'clerk', 'treasurer') and t in ('church', 'company'))
  ) then
    raise exception 'The role % cannot be held at a % level', new.role, t using errcode = 'check_violation';
  end if;

  new.assigned_by := coalesce(auth.uid(), new.assigned_by);
  return new;
end $$;

create trigger role_assignments_guard
  before insert or update on public.role_assignments
  for each row execute function private.role_assignments_guard();

-- -----------------------------------------------------------------------------
-- households and the member register (kept by the church clerk)
-- -----------------------------------------------------------------------------
create table public.households (
  id         uuid primary key default gen_random_uuid(),
  org_id     uuid not null references public.organizations(id) on delete restrict,
  name       text not null check (char_length(name) between 2 and 120),
  area       text check (area is null or char_length(area) <= 120),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index households_org_idx on public.households(org_id);
create trigger households_touch before update on public.households
  for each row execute function private.touch_updated_at();

create table public.members (
  id            uuid primary key default gen_random_uuid(),
  org_id        uuid not null references public.organizations(id) on delete restrict,
  household_id  uuid references public.households(id) on delete set null,
  profile_id    uuid unique references public.profiles(id) on delete set null,
  full_name     text not null check (char_length(full_name) between 2 and 120),
  gender        text check (gender in ('female', 'male')),
  date_of_birth date check (date_of_birth > date '1900-01-01'),
  phone         text check (phone is null or phone ~ '^\+?[0-9 ]{7,20}$'),
  email         text check (email is null or email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  status        public.membership_status not null default 'member',
  baptism_date  date,
  joined_on     date,
  joined_by     text check (joined_by is null or joined_by in ('baptism', 'profession_of_faith', 'transfer')),
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index members_org_idx on public.members(org_id);
create index members_household_idx on public.members(household_id);
create trigger members_touch before update on public.members
  for each row execute function private.touch_updated_at();

-- A member's household must belong to the same church.
create or replace function private.members_household_guard()
returns trigger language plpgsql set search_path = '' as $$
begin
  if new.household_id is not null and not exists (
    select 1 from public.households h where h.id = new.household_id and h.org_id = new.org_id
  ) then
    raise exception 'Household belongs to a different church' using errcode = 'check_violation';
  end if;
  if not exists (
    select 1 from public.organizations o where o.id = new.org_id and o.type in ('church', 'company')
  ) then
    raise exception 'Members are registered at a church or company' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create trigger members_household_guard
  before insert or update on public.members
  for each row execute function private.members_household_guard();
