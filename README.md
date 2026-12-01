# Hema

**Hema** is a church community and administration app for a church organized as
union → field → district → church or company → members. Every level gets its own
space. Officers report once and the reports roll up. The treasurer keeps full books,
with giving built in in the Bahasha fruit style instead of CFMS. Every change is
audited, and a voice assistant answers in English and Swahili.

It is built in **Flutter** (Android and web) on **Supabase** (Postgres with row level
security, Auth, Storage, Realtime, Edge Functions). It uses free tiers only.

> Status: **Sprint 1 of 6: Foundation.** See [Roadmap](#roadmap).

---

## What is in Sprint 1

| Area | What you get |
|---|---|
| Organization tree | Union → field → district → church/company. The tree's shape is enforced by the database. |
| Roles | 15 roles, each held at an organization with a `term_start` and `term_end`. Access ends automatically when the term ends. |
| Row level security | Every table has `org_id` and RLS. People see their own level and below, never sideways. Visitors see the public church directory only. |
| Audit trail | Every insert, update and delete records who, when, old/new values, request id, IP and user agent. It is append-only and hash-chained. |
| Member register | Households and members, readable by the clerk, pastor, elders, field officers and auditors over that church. |
| App | Fruit-style UI with the SDA logo, English/Swahili, bottom navigation (Home, Spaces, Ask, Events, Me, plus Work for leaders), floating mic, Sabbath sunset time, church finder, app lock and a demo role switcher. |
| Automation | A daily Supabase keepalive, CI (app checks and database RLS tests) and automatic database deploys. |

---

## From a fresh machine to a running demo

### 1. Install the tools

- [Flutter](https://docs.flutter.dev/get-started/install) (stable channel, 3.44 or newer)
- [Node.js](https://nodejs.org) 20 or newer (for `npx supabase`)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (for the local database)
- Git

### 2. Get the code

```bash
git clone https://github.com/bahashaSDA/HEMA.git
cd HEMA
```

### 3. Run the database locally

```bash
npx supabase start          # first run downloads images; takes a while
npx supabase test db        # RLS + audit tests: all must pass
```

`start` prints a local **API URL** and an **anon key**. `npx supabase db reset`
rebuilds the database from the migrations and loads the demo seed again.

### 4. Run the app against the local database

```bash
cd app
flutter pub get
flutter run \
  --dart-define=SUPABASE_URL=http://10.0.2.2:55321 \
  --dart-define=SUPABASE_ANON_KEY=<anon key from step 3> \
  --dart-define=DEMO=true \
  --dart-define=DEMO_PASSWORD=HemaDemo#2026
```

Use `10.0.2.2` on the Android emulator. On a real phone, use your PC's LAN IP. On
web (`flutter run -d chrome`), use `http://127.0.0.1:55321`.

### 5. Put the database on the live Supabase project

The live project is `ttgogmxnpqmlgthzcsjh`. Add these GitHub secrets under
**Settings → Secrets and variables → Actions**:

| Secret | Where to get it | Used by |
|---|---|---|
| `SUPABASE_ANON_KEY` | Supabase → Project Settings → API → anon / publishable key | Keepalive |
| `SUPABASE_ACCESS_TOKEN` | supabase.com/dashboard/account/tokens | Database deploy |
| `SUPABASE_DB_PASSWORD` | The password you set when you created the project | Database deploy |

Then open **Actions → Deploy database → Run workflow**. Tick **seed** the first time
to load the demo data. After that, every new migration pushed to `main` deploys
itself.

Also set these in the Supabase dashboard. They are already set for local
development in `supabase/config.jsonc`.

- **Authentication → Providers → Email:** minimum password length 10, and require
  lower case, upper case and digits.
- **Authentication → Providers → Email:** turn on *Secure password change* and
  *Confirm email*.
- **API settings:** expose the `public` schema only (remove `graphql_public`).

### 6. Build an APK for a phone

```bash
cd app
flutter build apk --release --obfuscate --split-debug-info=build/symbols \
  --dart-define=SUPABASE_URL=https://ttgogmxnpqmlgthzcsjh.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon or publishable key>
```

Add `--dart-define=DEMO=true --dart-define=DEMO_PASSWORD=HemaDemo#2026` only for
a demo-day build. Never give a demo build to members. To sign with your own key,
create `app/android/key.properties` (it is git-ignored):

```properties
storeFile=/absolute/path/to/hema-release.jks
storePassword=...
keyAlias=hema
keyPassword=...
```

---

## Demo accounts

All accounts are fictional and share the password `HemaDemo#2026`. Each email is
`<name>.demo@example.org`.

| Login | Role | Where |
|---|---|---|
| member | Member | Maua Central SDA |
| memberb | Member | Meru Central SDA (a different church, used to prove "never sideways") |
| clerk / treasurer / elder / deacon | Church officers | Maua Central SDA |
| deptleader | Department leader (Publishing) | Maua Central SDA |
| choir / youth | Choir leader / Youth director | Maua Central SDA |
| le | Literature evangelist | Kilima Field |
| pastor | Pastor | Maua District (3 churches) |
| director / fieldadmin | Field director / Field admin | Kilima Field |
| auditor | Auditor, read-only for a 30-day window | Kilima Field |
| superadmin | Super admin | Mlima Union |
| formerelder | Elder whose term ended last month | Meru Central SDA |

Before any real data goes in, remove the demo logins:
`delete from auth.users where email like '%.demo@example.org';`

---

## Test checklist (Sprint 1)

- [ ] `npx supabase test db`: all 33 checks pass.
- [ ] `cd app && flutter analyze`: no issues. `flutter test`: all pass.
- [ ] Open the app signed out and choose **Look around as a visitor**. The church finder lists 9 churches, the Work tab is hidden, and Me shows *Sign in*.
- [ ] Switch to **Member (Maua Central)**. Home greets you by name and shows Maua Central's service times and this week's Sabbath sunset. There is no Work tab.
- [ ] Switch to **Clerk**. Work → Member register lists only Maua Central members.
- [ ] Switch to **Pastor**. The register lists members of the 3 Maua District churches only.
- [ ] Switch to **Field admin**. The register lists all 150 members.
- [ ] Switch to **Super admin**. The register shows only their own entry (platform owners don't read member data by default).
- [ ] Switch to **Former elder**. No Work tab; the ended term grants nothing.
- [ ] Me → Language → Kiswahili. The whole app switches, and the choice is saved to the profile.
- [ ] Me → App lock on. Background the app for over a minute and come back: it asks for your fingerprint or PIN.
- [ ] Create a new account with a weak password: it is refused with the password rule shown.
- [ ] On a 360 px wide screen (e.g. a small Android emulator), nothing overflows.
- [ ] Supabase SQL editor: `select count(*) from audit_log;` grows after every change. `update audit_log set action='x';` is refused.

---

## Repository layout

```
app/                    Flutter app (Android + web)
  lib/core/             theme, config, security, data, Sabbath sunset
  lib/features/         auth, home, spaces, ask, events, me, work
  lib/l10n/             app_en.arb, app_sw.arb (all UI text)
supabase/
  migrations/           schema, RLS helpers, audit, policies, heartbeat
  seed.sql              fictional demo data
  tests/database/       pgTAP RLS + audit tests
.github/workflows/      CI, database deploy, Supabase keepalive
SECURITY.md             the security model and how to report a problem
```

## Roadmap

1. **Foundation**: tree, roles, RLS, audit, app shell *(done)*
2. **Community**: spaces, feeds, chat, audiences, join requests, guest access, events with QR, notifications with Sabbath quiet hours, church map
3. **Reports, publishing, staff attendance**
4. **Treasury, Excel, audit**, with Bahasha fruit giving (online first, Bluetooth to CVendor when offline) replacing CFMS
5. **AI receptionist and voice** (Groq, Whisper, library with citations)
6. **Automations engine, dashboards, polish**
