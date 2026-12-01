-- =============================================================================
-- Hema · Demo seed (Sprint 1)
--
-- FICTIONAL DATA ONLY. Every person, phone number and e-mail here is made up.
-- E-mails use example.org (reserved for documentation). Phone numbers use the
-- +254 700 000 xxx range. Never load real member data into a demo.
--
-- Demo logins (all share one password, see README "Demo accounts"). They exist
-- so the in-app role switcher works on stage. Remove them before real use:
--   delete from auth.users where email like '%.demo@example.org';
-- =============================================================================

set search_path = public, extensions;
select setseed(0.2026);

-- -----------------------------------------------------------------------------
-- Organization tree: 1 union, 1 field, 3 districts, 9 churches (Meru region)
-- -----------------------------------------------------------------------------
insert into organizations (id, parent_id, type, name, code, latitude, longitude, phone, service_times) values
  ('10000000-0000-0000-0000-000000000001', null, 'union', 'Mlima Union (demo)', 'MLU', -1.2864, 36.8172, '+254 700 000 001', '{}'),
  ('20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'field', 'Kilima Field (demo)', 'KLF', 0.0470, 37.6559, '+254 700 000 002', '{}');

insert into organizations (id, parent_id, type, name, code, latitude, longitude) values
  ('30000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001', 'district', 'Maua District', 'D-MAUA', 0.2333, 37.9400),
  ('30000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001', 'district', 'Meru Town District', 'D-MERU', 0.0470, 37.6559),
  ('30000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000001', 'district', 'Nkubu District', 'D-NKUBU', -0.0667, 37.6667);

insert into organizations (id, parent_id, type, name, code, latitude, longitude, phone, service_times) values
  ('40000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', 'church', 'Maua Central SDA (demo)', 'C-MAUA-CEN', 0.2321, 37.9405, '+254 700 000 101', '{"sabbath_school":"09:00","divine_service":"11:00","afternoon":"14:30"}'),
  ('40000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000001', 'church', 'Kangeta SDA (demo)', 'C-KANGETA', 0.2140, 37.9612, '+254 700 000 102', '{"sabbath_school":"09:00","divine_service":"11:00"}'),
  ('40000000-0000-0000-0000-000000000003', '30000000-0000-0000-0000-000000000001', 'company', 'Mikinduri Company (demo)', 'C-MIKINDURI', 0.1210, 37.8550, '+254 700 000 103', '{"sabbath_school":"09:30","divine_service":"11:15"}'),
  ('40000000-0000-0000-0000-000000000004', '30000000-0000-0000-0000-000000000002', 'church', 'Meru Central SDA (demo)', 'C-MERU-CEN', 0.0495, 37.6490, '+254 700 000 104', '{"sabbath_school":"08:45","divine_service":"10:45"}'),
  ('40000000-0000-0000-0000-000000000005', '30000000-0000-0000-0000-000000000002', 'church', 'Gakoromone SDA (demo)', 'C-GAKORO', 0.0560, 37.6620, '+254 700 000 105', '{"sabbath_school":"09:00","divine_service":"11:00"}'),
  ('40000000-0000-0000-0000-000000000006', '30000000-0000-0000-0000-000000000002', 'church', 'Makutano SDA (demo)', 'C-MAKUTANO', 0.0380, 37.6450, '+254 700 000 106', '{"sabbath_school":"09:00","divine_service":"11:00"}'),
  ('40000000-0000-0000-0000-000000000007', '30000000-0000-0000-0000-000000000003', 'church', 'Nkubu Central SDA (demo)', 'C-NKUBU-CEN', -0.0660, 37.6680, '+254 700 000 107', '{"sabbath_school":"09:00","divine_service":"11:00"}'),
  ('40000000-0000-0000-0000-000000000008', '30000000-0000-0000-0000-000000000003', 'church', 'Kanyakine SDA (demo)', 'C-KANYAKINE', -0.0950, 37.6400, '+254 700 000 108', '{"sabbath_school":"09:00","divine_service":"11:00"}'),
  ('40000000-0000-0000-0000-000000000009', '30000000-0000-0000-0000-000000000003', 'company', 'Igoji Company (demo)', 'C-IGOJI', -0.1450, 37.6650, '+254 700 000 109', '{"sabbath_school":"09:30","divine_service":"11:15"}');

-- -----------------------------------------------------------------------------
-- Departments
-- -----------------------------------------------------------------------------
insert into departments (code, name_en, name_sw) values
  ('sabbath_school',       'Sabbath School',        'Shule ya Sabato'),
  ('personal_ministries',  'Personal Ministries',   'Huduma za Kibinafsi'),
  ('youth',                'Youth Ministries',      'Huduma za Vijana'),
  ('womens_ministries',    'Women''s Ministries',   'Huduma za Akina Mama'),
  ('health',               'Health Ministries',     'Huduma za Afya'),
  ('publishing',           'Publishing Ministries', 'Huduma za Uchapishaji'),
  ('stewardship',          'Stewardship',           'Uwakili'),
  ('childrens_ministries', 'Children''s Ministries','Huduma za Watoto'),
  ('adventist_men',        'Adventist Men',         'Wanaume Waadventista'),
  ('family_ministries',    'Family Ministries',     'Huduma za Familia'),
  ('community_services',   'Community Services',    'Huduma kwa Jamii'),
  ('communication',        'Communication',         'Mawasiliano'),
  ('music',                'Music',                 'Muziki');

-- -----------------------------------------------------------------------------
-- Demo accounts — one per role. Password: HemaDemo#2026
-- -----------------------------------------------------------------------------
create temporary table demo_users (n int, email text, full_name text, home uuid, lang text);
insert into demo_users values
  ( 1, 'superadmin.demo@example.org',  'Baraka Mwiti',     '40000000-0000-0000-0000-000000000004', 'en'),
  ( 2, 'fieldadmin.demo@example.org',  'Neema Kathure',    '40000000-0000-0000-0000-000000000004', 'en'),
  ( 3, 'director.demo@example.org',    'Daudi Murithi',    '40000000-0000-0000-0000-000000000004', 'sw'),
  ( 4, 'auditor.demo@example.org',     'Rehema Gacheri',   '40000000-0000-0000-0000-000000000005', 'en'),
  ( 5, 'pastor.demo@example.org',      'Pst. Elias Mutuma','40000000-0000-0000-0000-000000000002', 'sw'),
  ( 6, 'clerk.demo@example.org',       'Mercy Karimi',     '40000000-0000-0000-0000-000000000001', 'en'),
  ( 7, 'treasurer.demo@example.org',   'Josphat Kirimi',   '40000000-0000-0000-0000-000000000001', 'en'),
  ( 8, 'elder.demo@example.org',       'Samuel Mbaabu',    '40000000-0000-0000-0000-000000000001', 'sw'),
  ( 9, 'deacon.demo@example.org',      'Peter Gitonga',    '40000000-0000-0000-0000-000000000001', 'en'),
  (10, 'deptleader.demo@example.org',  'Faith Nkatha',     '40000000-0000-0000-0000-000000000001', 'en'),
  (11, 'choir.demo@example.org',       'Joy Makena',       '40000000-0000-0000-0000-000000000001', 'sw'),
  (12, 'youth.demo@example.org',       'Kevin Mugambi',    '40000000-0000-0000-0000-000000000001', 'en'),
  (13, 'le.demo@example.org',          'Ruth Kanana',      '40000000-0000-0000-0000-000000000007', 'sw'),
  (14, 'member.demo@example.org',      'Amani Kendi',      '40000000-0000-0000-0000-000000000001', 'sw'),
  (15, 'memberb.demo@example.org',     'Tumaini Mwenda',   '40000000-0000-0000-0000-000000000004', 'en'),
  (16, 'formerelder.demo@example.org', 'Simon Kaberia',    '40000000-0000-0000-0000-000000000004', 'en');

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new, recovery_token
)
select
  '00000000-0000-0000-0000-000000000000',
  ('a0000000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid,
  'authenticated', 'authenticated', email,
  extensions.crypt('HemaDemo#2026', extensions.gen_salt('bf', 10)),
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  jsonb_build_object('full_name', full_name, 'home_org_id', home, 'language', lang, 'demo', true),
  now(), now(), '', '', '', ''
from demo_users;

insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), u.id, u.id::text,
       jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
       'email', now(), now(), now()
from auth.users u where u.email like '%.demo@example.org';

-- Fake phones for the demo profiles.
update profiles p set phone = '+254700000' || lpad((200 + substr(p.id::text, 25)::int)::text, 3, '0')
where p.id::text like 'a0000000-%';

-- -----------------------------------------------------------------------------
-- Role assignments
-- -----------------------------------------------------------------------------
insert into role_assignments (user_id, org_id, role, department, term_start, term_end) values
  ('a0000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'super_admin',  null, current_date - 365, null),
  ('a0000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001', 'field_admin',  null, current_date - 365, null),
  ('a0000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000001', 'field_director', null, current_date - 365, null),
  -- The auditor's access window: read-only, open for 30 days only (AUD-09).
  ('a0000000-0000-0000-0000-000000000004', '20000000-0000-0000-0000-000000000001', 'auditor',      null, current_date - 1, current_date + 30),
  ('a0000000-0000-0000-0000-000000000005', '30000000-0000-0000-0000-000000000001', 'pastor',       null, current_date - 365, null),
  ('a0000000-0000-0000-0000-000000000006', '40000000-0000-0000-0000-000000000001', 'clerk',        null, current_date - 300, current_date + 400),
  ('a0000000-0000-0000-0000-000000000007', '40000000-0000-0000-0000-000000000001', 'treasurer',    null, current_date - 300, current_date + 400),
  ('a0000000-0000-0000-0000-000000000008', '40000000-0000-0000-0000-000000000001', 'elder',        null, current_date - 300, current_date + 400),
  ('a0000000-0000-0000-0000-000000000009', '40000000-0000-0000-0000-000000000001', 'deacon',       null, current_date - 300, current_date + 400),
  ('a0000000-0000-0000-0000-000000000010', '40000000-0000-0000-0000-000000000001', 'department_leader', 'publishing', current_date - 300, current_date + 400),
  ('a0000000-0000-0000-0000-000000000011', '40000000-0000-0000-0000-000000000001', 'choir_leader', null, current_date - 300, current_date + 400),
  ('a0000000-0000-0000-0000-000000000012', '40000000-0000-0000-0000-000000000001', 'youth_director', null, current_date - 300, current_date + 400),
  ('a0000000-0000-0000-0000-000000000013', '20000000-0000-0000-0000-000000000001', 'literature_evangelist', null, current_date - 200, null),
  -- A term that already ended: this person must see nothing through it.
  ('a0000000-0000-0000-0000-000000000016', '40000000-0000-0000-0000-000000000004', 'elder',        null, current_date - 400, current_date - 30);

-- Everyone with a home church is a member there.
insert into role_assignments (user_id, org_id, role, term_start)
select p.id, p.home_org_id, 'member', current_date - 400
from profiles p where p.id::text like 'a0000000-%' and p.home_org_id is not null;

-- -----------------------------------------------------------------------------
-- Households and members: 150 fictional people across the 9 churches.
-- -----------------------------------------------------------------------------
insert into households (org_id, name, area)
select o.id, 'Household ' || o.code || '-' || h, (array['Township','Kiirua','Gitoro','Kinoru','Mjini','Kaaga'])[h]
from organizations o cross join generate_series(1, 6) h
where o.type in ('church', 'company');

-- The demo accounts that have a home church get a register entry linked to their login.
insert into members (org_id, profile_id, full_name, gender, phone, status, baptism_date, joined_on, joined_by)
select p.home_org_id, p.id, p.full_name,
       case when p.full_name ~ '^(Neema|Rehema|Mercy|Faith|Joy|Ruth|Amani|Tumaini)' then 'female' else 'male' end,
       p.phone, 'member', current_date - 3000, current_date - 3000, 'baptism'
from profiles p where p.id::text like 'a0000000-%' and p.home_org_id is not null;

with first_names as (
  select array['Mary','John','Grace','Joseph','Esther','David','Lucy','Paul','Ann','James','Joyce','Moses',
               'Jane','Daniel','Purity','Stephen','Agnes','Martin','Caroline','Brian','Winfred','Dennis',
               'Doreen','Collins','Sharon','Victor','Edith','Felix','Gladys','Isaac'] as a
), last_names as (
  select array['Mutwiri','Kaimenyi','Nkirote','Muriuki','Kinoti','Gatwiri','Mwirigi','Kawira','Kiambi',
               'Njeru','Kendi','Mbae','Muthoni','Kiogora','Riungu','Kathambi','Mukiri','Gikunda',
               'Mwende','Kobia'] as a
), gen as (
  select g,
         (select a from first_names)[1 + floor(random() * 30)::int] as fn,
         (select a from last_names)[1 + floor(random() * 20)::int] as ln,
         (select id from organizations where type in ('church', 'company') order by code offset (g % 9) limit 1) as org
  from generate_series(1, 150 - (select count(*) from members)::int) g
)
insert into members (org_id, household_id, full_name, gender, date_of_birth, phone, status, baptism_date, joined_on, joined_by)
select gen.org,
       (select h.id from households h where h.org_id = gen.org order by h.name offset (gen.g % 6) limit 1),
       gen.fn || ' ' || gen.ln,
       case when gen.fn in ('Mary','Grace','Esther','Lucy','Ann','Joyce','Jane','Purity','Agnes','Caroline',
                            'Winfred','Doreen','Sharon','Edith','Gladys') then 'female' else 'male' end,
       date '1950-01-01' + floor(random() * 22000)::int,
       '+254700' || lpad((1000 + gen.g)::text, 6, '0'),
       case when gen.g % 15 = 0 then 'interest'::membership_status else 'member'::membership_status end,
       case when gen.g % 15 = 0 then null else current_date - floor(random() * 7000)::int end,
       current_date - floor(random() * 7000)::int,
       (array['baptism','profession_of_faith','transfer'])[1 + (gen.g % 3)]
from gen;

drop table demo_users;
