# Supabase Backend Setup (Patient + Doctor APIs)

This project now uses real Supabase tables for patient flows.  
If you see errors like:

`Could not find the table 'public.journal_entries' (PGRST205)`

it means schema setup was not run yet.

## 1) Open SQL Editor

Project dashboard: [mgomitoalgydmqctostx](https://supabase.com/dashboard/project/mgomitoalgydmqctostx)

Go to:

- `SQL Editor` → `New query`

## 2) Run schema script

Copy-paste and execute:

- `docs/SUPABASE_BACKEND_SCHEMA.sql`

This creates:

- `profiles`
- `doctor_verifications`
- `journal_entries`
- `reminders`
- `scan_history`
- `appointments`
- `recommendations`
- `complaints`
- `chats`
- `ai_chat_history`
- `doctor_availability`
- `chat_threads`
- `chat_messages`
- `doctor_notifications`

And RLS policies for authenticated users.

## 3) Verify quickly

Open `Table Editor` and confirm tables exist.

Then test app:

1. Sign up / login
2. Add journal entry (should save + appear after refresh)
3. Add reminder
4. Submit complaint (Help → **File a Complaint**); view list under **My complaints**
5. Book appointment

## 4) API process (where backend is built)

In this architecture:

- **Backend = Supabase Postgres + RLS policies + (optional) Edge Functions**
- Your Flutter app calls Supabase directly using:
  - `lib/services/patient_data_service.dart`
  - `lib/services/auth_service.dart`

So you “build APIs” by:

1. Creating/updating tables in SQL Editor
2. Defining RLS policies
3. (Optional) adding RPC/Edge Functions for advanced logic

## 5) Admin complaints + manage users (RLS)

### 5a) Admin complaints

The admin screens load from `public.complaints` using the same **anon** key + the **logged-in user’s JWT**.  
Patients only see their own rows; **admins** need extra RLS policies.

After `SUPABASE_BACKEND_SCHEMA.sql` is applied, also run:

- `docs/SUPABASE_ADMIN_RLS.sql`

That adds `public.is_admin()` and policies so users with `profiles.role = 'admin'` can:

- `SELECT` / `UPDATE` / `DELETE` all complaints  
- `SELECT` all profiles (for complainant / doctor names)
- `SELECT` all appointments (platform / per-doctor ratings in the admin app)

**Make a user an admin** (one-time, in SQL Editor — use their auth user UUID from **Authentication → Users**):

```sql
update public.profiles
set role = 'admin'
where id = 'PASTE_USER_UUID_HERE';
```

**Security:** Never put the **service_role / secret** API key in the Flutter app. Only the **anon / publishable** key belongs in `lib/config/supabase_config.dart`. If a secret was ever shared publicly, **rotate it** in **Project Settings → API**.

### 5b) Admin “Manage users” (block / unblock)

Run **once** in the SQL Editor (file is self-contained — includes `is_admin()` and `profiles_select_admin`):

- `docs/SUPABASE_PROFILES_BLOCKED_ADMIN_UPDATE.sql`

**Paste only the SQL from the file** (not the filename or paths). If Postgres says *syntax error at or near …*, you pasted non-SQL text.

This adds `profiles.is_blocked`, lets admins **select** all profiles and **update** rows (toggle blocked). The Flutter screen uses `lib/services/admin_users_service.dart`.

For **complaints** admin tools, still run `docs/SUPABASE_ADMIN_RLS.sql` (complaint policies) if you have not already.

> **Note:** Blocking is stored in the database; to fully lock a user out of data you can add more RLS later (e.g. deny reads when `is_blocked`).

### 5c) Doctor verification document uploads (Storage)

To store doctor signup documents (medical license, degree certificate, CNIC, specialization) and allow admin review, run:

- `docs/SUPABASE_DOCTOR_DOCUMENTS_STORAGE.sql`

This creates a private `doctor-documents` bucket and RLS policies so:

- doctors can upload/read files in their own folder (`<doctor_uuid>/...`)
- admins can read all doctor docs for review

## 6) Optional next step

If you want stricter production backend:

- move inserts/updates to Supabase Edge Functions
- keep Flutter with only `anon` key
- enforce all business rules server-side
