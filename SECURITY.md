# Hema security model

Hema holds church membership records and, from Sprint 4, money. Security is
built into every layer. The database is the final gate, so a bug in the app
or a modified APK still can't read or change what the user isn't allowed to.

## Reporting a problem

Please don't open a public issue for a security problem. Contact the
repository owners privately through GitHub (Security → Report a vulnerability).

## Principles

1. **Deny by default.** New tables get no grants (`alter default privileges`).
   Each table's grants are listed explicitly, including which columns may be
   updated. There is no `DELETE` grant anywhere: records are ended or archived.
2. **Two locks on every table.** SQL grants decide which verbs and columns are
   allowed. Row level security decides which rows.
3. **The database enforces the rules, not the UI.** Hiding a button is only a
   convenience. Every rule that matters is a policy, trigger or constraint.
4. **Least privilege and segregation of duties.** Nobody can grant or change
   their own roles. Each grantor can only grant downward (clerk → member;
   pastor → church officers; field admin → anything except admin/auditor).
5. **Nothing secret in the app.** The APK contains only the public anon or
   publishable key. The app refuses to start if a `service_role` or
   `sb_secret_` key is passed in.

## Access model

- Roles are held at an organization with `term_start` and `term_end`. A role
  covers that organization **and everything below it, never sideways**.
- A role is active only inside its term. Access ends at `term_end` without
  any job having to run.
- Visitors (signed out) can read only the public church directory and
  department list.
- The member register is readable by the clerk, pastor, elders, field
  officers and auditors over that church. Each member sees only their own
  entry.
- The **super admin does not read member data by default**, as the catalog
  requires. Platform ownership is separate from pastoral data.
- **Auditors** are read-only, and only for the dates of their term (their
  access window).
- All helper functions (`has_role`, `is_ancestor`, `user_org_ids`, …) are
  `SECURITY DEFINER` with an empty `search_path`, and live in the `private`
  schema, which the API doesn't expose.

## Audit trail

- A generic trigger on every business table records the table, row id, action,
  old JSON, new JSON, changed fields, user, database role, request id, client
  IP, user agent and time.
- `audit_log` is append-only. A trigger refuses UPDATE, DELETE and TRUNCATE for
  **every** role, including `service_role` and the table owner.
- **Tamper evidence:** each row stores `sha256(previous hash + row)`.
  `select * from verify_audit_chain();` recomputes the chain and reports the
  first row that was changed. Only someone with full database superuser
  rights could even attempt this, and the test suite proves it is detected.
- A database test fails if any business table is missing the audit trigger,
  RLS or an `org_id` column.

## Authentication

- Email and password. The minimum is 10 characters, with upper and lower case
  letters and digits. The server enforces this (`config.jsonc` locally;
  dashboard settings in production), and the app checks the same rule.
- Changing a password needs a recent sign-in. Changing an email needs
  confirmation on both addresses. Anonymous sign-ins are off.
- Error messages are generic ("email and password do not match") and never
  reveal whether an account exists.
- Supabase Auth rate-limits sign-in attempts. The app shows "too many
  attempts" and doesn't retry automatically.

## On the phone

- The session (access and refresh token) is stored in the **Android
  Keystore-backed secure storage**, not plain preferences.
- **App lock:** an optional fingerprint, face or PIN gate when the app opens
  and after 60 seconds in the background. The app proves the lock works
  before enabling it, so nobody locks themselves out.
- **No backups:** `allowBackup=false` and data-extraction rules exclude
  everything from cloud backup and device-to-device transfer.
- **HTTPS only:** cleartext traffic is disabled in release builds, and only
  system CAs are trusted. Certificates a user installs are ignored, which
  blocks the common "install a proxy certificate" interception. Debug builds
  allow HTTP only to the local development database.
- Release builds are shrunk and obfuscated (R8 + `--obfuscate`). They refuse
  a non-HTTPS backend URL.
- Password fields have no autocorrect or suggestions (keyboards can't learn
  them), are length-limited, and are cleared right after use.
- Every API request carries a per-launch `x-request-id`, which the audit
  trail stores so an auditor can follow one session's actions.

## Operations

- Database changes go only through migrations in `supabase/migrations`,
  deployed by GitHub Actions. The database password and access token live
  only in GitHub's encrypted secrets.
- CI runs the RLS and audit test suite on every push, plus a check that no
  secrets are committed.
- The demo seed contains fictional people only (`example.org` emails,
  `+254 700 000 xxx` numbers). Remove the demo logins before real data goes in.

## Known limits (planned work)

- **Certificate pinning** isn't enabled. Supabase rotates its certificates, so
  pinning needs a backup pin and a rotation plan; it's planned once Hema has a
  custom domain.
- **Screenshot blocking** (FLAG_SECURE) for the register and treasury screens
  is planned with Sprint 4.
- **Off-site audit log shipping** (e.g. daily export of `audit_log` hashes to
  separate storage) would protect against a compromised database superuser.
  It's planned for Sprint 6.
