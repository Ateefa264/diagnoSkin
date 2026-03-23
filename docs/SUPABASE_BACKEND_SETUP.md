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
4. Submit complaint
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

## 5) Optional next step

If you want stricter production backend:

- move inserts/updates to Supabase Edge Functions
- keep Flutter with only `anon` key
- enforce all business rules server-side
