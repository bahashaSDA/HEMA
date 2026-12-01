-- =============================================================================
-- Hema · Sprint 1 · RLS and audit tests (pgTAP). Run: npx supabase test db
-- Uses the demo seed. Each block signs in as one demo account by setting the
-- JWT claims PostgREST would set, then checks what that person can see and do.
-- =============================================================================
begin;
select plan(33);

-- Expected counts, computed as the table owner before switching roles.
create temp table exp as
select
  (select count(*) from public.members where org_id = '40000000-0000-0000-0000-000000000001') as church_a,
  (select count(*) from public.members m join public.organizations o on o.id = m.org_id
     where o.parent_id = '30000000-0000-0000-0000-000000000001') as district_1,
  (select count(*) from public.members) as all_members,
  (select id from public.members where org_id = '40000000-0000-0000-0000-000000000001'
     and profile_id is null order by full_name limit 1) as a_member_in_a,
  (select id from public.members where org_id = '40000000-0000-0000-0000-000000000004'
     and profile_id is null order by full_name limit 1) as a_member_in_b;
grant select on exp to anon, authenticated;

-- ---------------------------------------------------------------- structure
select is((select count(*) from pg_tables where schemaname = 'public' and not rowsecurity),
          0::bigint, 'every public table has row level security on');

select is((select count(*) from information_schema.tables t
           where t.table_schema = 'public' and t.table_type = 'BASE TABLE' and t.table_name <> 'audit_log'
             and not exists (select 1 from pg_trigger tr
                             where tr.tgrelid = format('public.%I', t.table_name)::regclass
                               and tr.tgname = 'audit_row')),
          0::bigint, 'every business table has the audit trigger');

select is((select count(*) from information_schema.tables t
           where t.table_schema = 'public' and t.table_type = 'BASE TABLE'
             and not exists (select 1 from information_schema.columns c
                             where c.table_schema = 'public' and c.table_name = t.table_name
                               and c.column_name = 'org_id')),
          0::bigint, 'every public table has an org_id column');

-- ---------------------------------------------------------------- visitor
set local role anon;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
select is((select count(*) from public.organizations), 14::bigint, 'visitor sees the public church directory');
select throws_ok('select count(*) from public.members', '42501', null, 'visitor cannot read the register');
select throws_ok('select count(*) from public.audit_log', '42501', null, 'visitor cannot read the audit log');

-- ---------------------------------------------------------------- member of church A
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000014","role":"authenticated"}', true);
select is((select count(*) from public.members), 1::bigint, 'member A sees only their own register entry');
select is((select count(*) from public.profiles), 1::bigint, 'member A sees only their own profile');
select is((select count(*) from public.audit_log), 0::bigint, 'member A sees no audit log');
select throws_ok(
  $$insert into public.role_assignments (user_id, org_id, role)
    values ('a0000000-0000-0000-0000-000000000015', '40000000-0000-0000-0000-000000000001', 'member')$$,
  '42501', null, 'member A cannot grant roles');
select throws_ok(
  $$update public.profiles set home_org_id = '40000000-0000-0000-0000-000000000002'
    where id = 'a0000000-0000-0000-0000-000000000014'$$,
  '42501', null, 'member A cannot move church by editing their profile');

-- ---------------------------------------------------------------- member of church B
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000015","role":"authenticated"}', true);
select is((select count(*) from public.members where org_id = '40000000-0000-0000-0000-000000000001'),
          0::bigint, 'member B sees nothing of church A''s register');

-- ---------------------------------------------------------------- clerk of church A
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000006","role":"authenticated"}', true);
select is((select count(*) from public.members where org_id = '40000000-0000-0000-0000-000000000001'),
          (select church_a from exp), 'clerk A sees all of church A''s register');
select is((select count(*) from public.members where org_id = '40000000-0000-0000-0000-000000000004'),
          0::bigint, 'clerk A sees nothing of church B (never sideways)');
select lives_ok(
  $$update public.members set phone = '+254700000999' where id = (select a_member_in_a from exp)$$,
  'clerk A can update a church A member');
-- RLS hides the row, so the update silently matches nothing (checked below).
select lives_ok(
  $$update public.members set phone = '+254700000998' where id = (select a_member_in_b from exp)$$,
  'clerk A''s update of a church B member is ignored, not applied');
select lives_ok(
  $$insert into public.role_assignments (user_id, org_id, role)
    values ('a0000000-0000-0000-0000-000000000015', '40000000-0000-0000-0000-000000000001', 'member')$$,
  'clerk A can admit a member to church A');
select throws_ok(
  $$insert into public.role_assignments (user_id, org_id, role)
    values ('a0000000-0000-0000-0000-000000000014', '40000000-0000-0000-0000-000000000001', 'treasurer')$$,
  '42501', null, 'clerk A cannot appoint a treasurer');
select throws_ok(
  $$insert into public.role_assignments (user_id, org_id, role)
    values ('a0000000-0000-0000-0000-000000000006', '40000000-0000-0000-0000-000000000002', 'member')$$,
  '42501', null, 'nobody can grant a role to themselves');

-- ---------------------------------------------------------------- pastor of district 1
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000005","role":"authenticated"}', true);
select is((select count(*) from public.members m join public.organizations o on o.id = m.org_id
           where o.parent_id = '30000000-0000-0000-0000-000000000001'),
          (select district_1 from exp), 'pastor sees every church in their district');
select is((select count(*) from public.members m join public.organizations o on o.id = m.org_id
           where o.parent_id = '30000000-0000-0000-0000-000000000002'),
          0::bigint, 'pastor sees nothing in another district');

-- ---------------------------------------------------------------- field admin
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000002","role":"authenticated"}', true);
select is((select count(*) from public.members), (select all_members from exp), 'field admin sees the whole field');

-- ---------------------------------------------------------------- auditor (read-only window)
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000004","role":"authenticated"}', true);
select ok((select count(*) from public.audit_log) > 0, 'auditor reads the audit log');
select lives_ok(
  $$update public.members set phone = '+254700000997' where id = (select a_member_in_a from exp)$$,
  'auditor''s update attempt is ignored, not applied');

-- ---------------------------------------------------------------- expired term
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000016","role":"authenticated"}', true);
select is((select count(*) from public.members), 1::bigint, 'an ended term grants nothing (only own entry visible)');

-- ---------------------------------------------------------------- super admin
select set_config('request.jwt.claims', '{"sub":"a0000000-0000-0000-0000-000000000001","role":"authenticated"}', true);
select is((select count(*) from public.members), 1::bigint, 'super admin does not see the register by default');

-- ---------------------------------------------------------------- audit trail
reset role;
select is((select count(*) from public.members where phone in ('+254700000998', '+254700000997')),
          0::bigint, 'neither the cross-church edit nor the auditor''s edit changed any record');
select is((select count(*) from public.audit_log
           where table_name = 'members' and action = 'UPDATE'
             and user_id = 'a0000000-0000-0000-0000-000000000006'),
          1::bigint, 'the clerk''s edit was audited with their user id');
select is((select count(*) from public.audit_log
           where table_name = 'members' and action = 'UPDATE'
             and user_id = 'a0000000-0000-0000-0000-000000000004'),
          0::bigint, 'the auditor''s blocked edit left no change');
select throws_ok('update public.audit_log set action = ''DELETE'' where id = 1', '42501', null,
                 'audit_log cannot be updated, even by the owner');
select throws_ok('delete from public.audit_log where id = 1', '42501', null,
                 'audit_log cannot be deleted, even by the owner');
select is((select ok from public.verify_audit_chain()), true, 'the audit hash chain verifies');

-- Simulate a database superuser tampering behind the app's back.
alter table public.audit_log disable trigger audit_log_no_update_delete;
update public.audit_log set new_data = '{"tampered":true}' where id = 2;
alter table public.audit_log enable trigger audit_log_no_update_delete;
select is((select first_bad_id from public.verify_audit_chain()), 2::bigint, 'tampering is detected by the hash chain');

select * from finish();
rollback;
