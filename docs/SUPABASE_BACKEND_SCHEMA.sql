-- diagnoSkin backend schema (patient flows)
-- Run in Supabase SQL Editor for project: mgomitoalgydmqctostx
-- Safe to rerun (uses IF NOT EXISTS / DROP POLICY IF EXISTS patterns).

-- Required extension for UUID helpers
create extension if not exists "pgcrypto";

-- Profiles (1:1 with auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'patient' check (role in ('patient', 'doctor', 'admin')),
  full_name text,
  email text,
  phone text,
  specialization text,
  date_of_birth date,
  blood_type text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Ensure newer profile columns exist even if table was created earlier.
alter table public.profiles add column if not exists gender text;
alter table public.profiles add column if not exists address text;
alter table public.profiles add column if not exists avatar_url text;
alter table public.profiles add column if not exists years_of_practice integer;

-- Doctor verification submissions (for admin approvals)
create table if not exists public.doctor_verifications (
  id uuid primary key default gen_random_uuid(),
  doctor_id uuid not null unique references auth.users(id) on delete cascade,
  email text,
  cnic text,
  phone text,
  gender text,
  medical_license_file text,
  degree_certificate_file text,
  cnic_document_file text,
  specialization_certificate_file text,
  has_specialization boolean not null default false,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Journal entries
create table if not exists public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  subtitle text,
  description text,
  tags text[] not null default '{}',
  mood text,
  entry_date timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Reminders
create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  time text,
  date text,
  "desc" text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Scan history
create table if not exists public.scan_history (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  result text,
  confidence integer default 0,
  description text,
  recommendations text[] not null default '{}',
  image_url text,
  date text,
  time text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Appointments
create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  doctor_id uuid references auth.users(id) on delete set null,
  patient_name text,
  patient_email text,
  doctor_name text,
  specialty text,
  appointment_date timestamptz not null,
  appointment_start_at timestamptz,
  appointment_end_at timestamptz,
  appointment_time text,
  type text,
  notes text,
  status text not null default 'Upcoming' check (status in ('Upcoming', 'Completed', 'Cancelled')),
  price numeric(10,2) default 0,
  rating integer check (rating between 1 and 5),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.appointments add column if not exists patient_name text;
alter table public.appointments add column if not exists patient_email text;
alter table public.appointments add column if not exists notes text;
alter table public.appointments add column if not exists rating_comment text;
alter table public.appointments add column if not exists appointment_start_at timestamptz;
alter table public.appointments add column if not exists appointment_end_at timestamptz;

-- Recommendations
create table if not exists public.recommendations (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid references auth.users(id) on delete cascade,
  title text not null,
  subtitle text,
  icon text,
  priority integer not null default 0,
  created_at timestamptz not null default now()
);

-- Complaints
create table if not exists public.complaints (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  doctor_id uuid references auth.users(id) on delete set null,
  category text not null,
  description text not null,
  attachment_path text,
  status text not null default 'Pending' check (status in ('Pending', 'Resolved')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.complaints
  add column if not exists complainant_id uuid references auth.users(id) on delete cascade;

-- Backfill: filer was always the patient on legacy rows
update public.complaints set complainant_id = patient_id where complainant_id is null;

create or replace function public.complaints_set_complainant_if_null()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if new.complainant_id is null then
    new.complainant_id := new.patient_id;
  end if;
  return new;
end;
$$;

drop trigger if exists complaints_complainant_default on public.complaints;
create trigger complaints_complainant_default
before insert on public.complaints
for each row execute procedure public.complaints_set_complainant_if_null();

-- Threaded replies on complaints (patient, named doctor, admin via RLS)
create table if not exists public.complaint_comments (
  id uuid primary key default gen_random_uuid(),
  complaint_id uuid not null references public.complaints(id) on delete cascade,
  author_id uuid not null references auth.users(id) on delete cascade,
  body text not null,
  author_display_name text,
  author_role text,
  created_at timestamptz not null default now(),
  constraint complaint_comments_body_nonempty check (char_length(trim(body)) > 0)
);

-- Patient chats list
create table if not exists public.chats (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  doctor_id uuid references auth.users(id) on delete set null,
  name text,
  doctor_name text,
  role text,
  last_message text,
  time text,
  is_online boolean not null default false,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

-- AI chat history summary
create table if not exists public.ai_chat_history (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  title text,
  summary text,
  date text,
  created_at timestamptz not null default now()
);

-- Doctor availability slots
create table if not exists public.doctor_availability (
  id uuid primary key default gen_random_uuid(),
  doctor_id uuid not null references auth.users(id) on delete cascade,
  day_of_week integer not null check (day_of_week between 1 and 7),
  available_date date,
  start_time text not null,
  end_time text not null,
  is_available boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.doctor_availability add column if not exists available_date date;

-- Chat threads + messages (doctor/patient)
create table if not exists public.chat_threads (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references auth.users(id) on delete cascade,
  doctor_id uuid not null references auth.users(id) on delete cascade,
  patient_name text,
  doctor_name text,
  last_message text,
  is_online boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (patient_id, doctor_id)
);
alter table public.chat_threads add column if not exists patient_name text;
alter table public.chat_threads add column if not exists doctor_name text;

create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  thread_id uuid not null references public.chat_threads(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  sender_role text not null check (sender_role in ('patient', 'doctor', 'admin')),
  message text not null,
  created_at timestamptz not null default now()
);

-- Doctor notifications
create table if not exists public.doctor_notifications (
  id uuid primary key default gen_random_uuid(),
  doctor_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  message text not null,
  type text not null default 'system',
  is_read boolean not null default false,
  related_appointment_id uuid references public.appointments(id) on delete set null,
  related_thread_id uuid references public.chat_threads(id) on delete set null,
  created_at timestamptz not null default now()
);

-- Call sessions (voice/video), gated by appointment time window
create table if not exists public.call_sessions (
  id uuid primary key default gen_random_uuid(),
  appointment_id uuid not null references public.appointments(id) on delete cascade,
  patient_id uuid not null references auth.users(id) on delete cascade,
  doctor_id uuid not null references auth.users(id) on delete cascade,
  call_type text not null check (call_type in ('voice', 'video')),
  status text not null default 'active' check (status in ('active', 'ended', 'cancelled')),
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Enable RLS
alter table public.profiles enable row level security;
alter table public.doctor_verifications enable row level security;
alter table public.journal_entries enable row level security;
alter table public.reminders enable row level security;
alter table public.scan_history enable row level security;
alter table public.appointments enable row level security;
alter table public.recommendations enable row level security;
alter table public.complaints enable row level security;
alter table public.complaint_comments enable row level security;
alter table public.chats enable row level security;
alter table public.ai_chat_history enable row level security;
alter table public.doctor_availability enable row level security;
alter table public.chat_threads enable row level security;
alter table public.chat_messages enable row level security;
alter table public.doctor_notifications enable row level security;
alter table public.call_sessions enable row level security;

-- Drop existing policies (idempotent)
drop policy if exists "profiles_select_own" on public.profiles;
drop policy if exists "profiles_select_complaint_counterparty" on public.profiles;
drop policy if exists "profiles_select_doctor_directory" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;
drop policy if exists "profiles_insert_own" on public.profiles;

drop policy if exists "doctor_verifications_select_own_or_admin" on public.doctor_verifications;
drop policy if exists "doctor_verifications_insert_own" on public.doctor_verifications;
drop policy if exists "doctor_verifications_update_own_or_admin" on public.doctor_verifications;

drop policy if exists "journal_entries_select_own" on public.journal_entries;
drop policy if exists "journal_entries_insert_own" on public.journal_entries;
drop policy if exists "journal_entries_update_own" on public.journal_entries;
drop policy if exists "journal_entries_delete_own" on public.journal_entries;

drop policy if exists "reminders_select_own" on public.reminders;
drop policy if exists "reminders_insert_own" on public.reminders;
drop policy if exists "reminders_update_own" on public.reminders;
drop policy if exists "reminders_delete_own" on public.reminders;

drop policy if exists "scan_history_select_own" on public.scan_history;
drop policy if exists "scan_history_insert_own" on public.scan_history;
drop policy if exists "scan_history_update_own" on public.scan_history;

drop policy if exists "appointments_select_own" on public.appointments;
drop policy if exists "appointments_insert_own" on public.appointments;
drop policy if exists "appointments_update_own" on public.appointments;
drop policy if exists "appointments_select_doctor" on public.appointments;
drop policy if exists "appointments_update_doctor" on public.appointments;

drop policy if exists "recommendations_select_for_patient" on public.recommendations;

drop policy if exists "complaints_select_own" on public.complaints;
drop policy if exists "complaints_insert_own" on public.complaints;
drop policy if exists "complaints_update_own" on public.complaints;
drop policy if exists "complaints_select_as_doctor" on public.complaints;
drop policy if exists "complaints_insert_as_doctor" on public.complaints;
drop policy if exists "complaint_comments_select_participants" on public.complaint_comments;
drop policy if exists "complaint_comments_insert_participant" on public.complaint_comments;

drop policy if exists "chats_select_own" on public.chats;
drop policy if exists "chats_insert_own" on public.chats;
drop policy if exists "chats_update_own" on public.chats;

drop policy if exists "ai_chat_history_select_own" on public.ai_chat_history;
drop policy if exists "ai_chat_history_insert_own" on public.ai_chat_history;
drop policy if exists "doctor_availability_select_own" on public.doctor_availability;
drop policy if exists "doctor_availability_select_for_booking" on public.doctor_availability;
drop policy if exists "doctor_availability_insert_own" on public.doctor_availability;
drop policy if exists "doctor_availability_update_own" on public.doctor_availability;
drop policy if exists "doctor_availability_delete_own" on public.doctor_availability;
drop policy if exists "chat_threads_select_member" on public.chat_threads;
drop policy if exists "chat_threads_insert_member" on public.chat_threads;
drop policy if exists "chat_threads_update_member" on public.chat_threads;
drop policy if exists "chat_messages_select_member" on public.chat_messages;
drop policy if exists "chat_messages_insert_member" on public.chat_messages;
drop policy if exists "doctor_notifications_select_own" on public.doctor_notifications;
drop policy if exists "doctor_notifications_insert_authenticated" on public.doctor_notifications;
drop policy if exists "doctor_notifications_update_own" on public.doctor_notifications;

drop policy if exists "call_sessions_select_participants" on public.call_sessions;
drop policy if exists "call_sessions_insert_participants" on public.call_sessions;
drop policy if exists "call_sessions_update_participants" on public.call_sessions;

-- Profiles policies
create policy "profiles_select_own"
on public.profiles for select
using (auth.uid() = id or role = 'doctor');

create policy "profiles_select_complaint_counterparty"
on public.profiles for select
using (
  exists (
    select 1
    from public.complaints c
    where
      (c.patient_id = profiles.id and c.doctor_id = auth.uid())
      or (c.doctor_id = profiles.id and c.patient_id = auth.uid())
  )
);

-- Lets patients (and anon) load doctor rows for directory + "View profile" / RPC fallback.
create policy "profiles_select_doctor_directory"
on public.profiles
for select
to authenticated, anon
using (lower(trim(coalesce(role, ''))) = 'doctor');

create policy "profiles_update_own"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

create policy "profiles_insert_own"
on public.profiles for insert
with check (auth.uid() = id);

-- Doctor verification policies
create policy "doctor_verifications_select_own_or_admin"
on public.doctor_verifications for select
using (
  auth.uid() = doctor_id
  or exists (
    select 1
    from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
);

create policy "doctor_verifications_insert_own"
on public.doctor_verifications for insert
with check (auth.uid() = doctor_id);

create policy "doctor_verifications_update_own_or_admin"
on public.doctor_verifications for update
using (
  auth.uid() = doctor_id
  or exists (
    select 1
    from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
)
with check (
  auth.uid() = doctor_id
  or exists (
    select 1
    from public.profiles p
    where p.id = auth.uid() and p.role = 'admin'
  )
);

-- Journal policies
create policy "journal_entries_select_own"
on public.journal_entries for select
using (auth.uid() = patient_id);

create policy "journal_entries_insert_own"
on public.journal_entries for insert
with check (auth.uid() = patient_id);

create policy "journal_entries_update_own"
on public.journal_entries for update
using (auth.uid() = patient_id)
with check (auth.uid() = patient_id);

create policy "journal_entries_delete_own"
on public.journal_entries for delete
using (auth.uid() = patient_id);

-- Reminders policies
create policy "reminders_select_own"
on public.reminders for select
using (auth.uid() = patient_id);

create policy "reminders_insert_own"
on public.reminders for insert
with check (auth.uid() = patient_id);

create policy "reminders_update_own"
on public.reminders for update
using (auth.uid() = patient_id)
with check (auth.uid() = patient_id);

create policy "reminders_delete_own"
on public.reminders for delete
using (auth.uid() = patient_id);

-- Scan history policies
create policy "scan_history_select_own"
on public.scan_history for select
using (auth.uid() = patient_id);

create policy "scan_history_insert_own"
on public.scan_history for insert
with check (auth.uid() = patient_id);

create policy "scan_history_update_own"
on public.scan_history for update
using (auth.uid() = patient_id)
with check (auth.uid() = patient_id);

-- Appointments policies
create policy "appointments_select_own"
on public.appointments for select
using (auth.uid() = patient_id);

create policy "appointments_insert_own"
on public.appointments for insert
with check (auth.uid() = patient_id);

create policy "appointments_update_own"
on public.appointments for update
using (auth.uid() = patient_id)
with check (auth.uid() = patient_id);

create policy "appointments_select_doctor"
on public.appointments for select
using (auth.uid() = doctor_id);

create policy "appointments_update_doctor"
on public.appointments for update
using (auth.uid() = doctor_id)
with check (auth.uid() = doctor_id);

-- Recommendations policy
create policy "recommendations_select_for_patient"
on public.recommendations for select
using (patient_id is null or patient_id = auth.uid());

-- Complaints policies (complainant_id: who filed; patient_id: patient subject of the complaint)
create policy "complaints_select_own"
on public.complaints for select
using (
  complainant_id = auth.uid()
  or (
    patient_id = auth.uid()
    and complainant_id is distinct from patient_id
  )
);

create policy "complaints_insert_own"
on public.complaints for insert
with check (patient_id = auth.uid());

create policy "complaints_insert_as_doctor"
on public.complaints for insert
with check (
  doctor_id = auth.uid()
  and complainant_id = auth.uid()
  and patient_id <> auth.uid()
  and exists (
    select 1
    from public.appointments a
    where a.doctor_id = auth.uid()
      and a.patient_id = complaints.patient_id
  )
);

create policy "complaints_update_own"
on public.complaints for update
using (complainant_id = auth.uid())
with check (complainant_id = auth.uid());

create policy "complaints_select_as_doctor"
on public.complaints for select
using (
  doctor_id = auth.uid()
  and complainant_id is distinct from doctor_id
);

-- Complaint comments: who may see / post on a complaint thread
create or replace function public.can_access_complaint(complaint_uuid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.complaints c
    where c.id = complaint_uuid
      and (
        c.patient_id = auth.uid()
        or (c.doctor_id is not null and c.doctor_id = auth.uid())
        or exists (
          select 1 from public.profiles p
          where p.id = auth.uid() and p.role = 'admin'
        )
      )
  );
$$;

grant execute on function public.can_access_complaint(uuid) to authenticated;

create or replace function public.complaint_comments_set_author_meta()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  select
    coalesce(nullif(trim(p.full_name), ''), nullif(trim(p.email::text), ''), 'User'),
    p.role::text
  into new.author_display_name, new.author_role
  from public.profiles p
  where p.id = new.author_id;
  new.author_display_name := coalesce(new.author_display_name, 'User');
  return new;
end;
$$;

drop trigger if exists complaint_comments_author_meta on public.complaint_comments;
create trigger complaint_comments_author_meta
before insert on public.complaint_comments
for each row execute procedure public.complaint_comments_set_author_meta();

create policy "complaint_comments_select_participants"
on public.complaint_comments for select
using (public.can_access_complaint(complaint_id));

create policy "complaint_comments_insert_participant"
on public.complaint_comments for insert
with check (
  author_id = auth.uid()
  and public.can_access_complaint(complaint_id)
);

-- Chats policies
create policy "chats_select_own"
on public.chats for select
using (auth.uid() = patient_id);

create policy "chats_insert_own"
on public.chats for insert
with check (auth.uid() = patient_id);

create policy "chats_update_own"
on public.chats for update
using (auth.uid() = patient_id)
with check (auth.uid() = patient_id);

-- AI history policies
create policy "ai_chat_history_select_own"
on public.ai_chat_history for select
using (auth.uid() = patient_id);

create policy "ai_chat_history_insert_own"
on public.ai_chat_history for insert
with check (auth.uid() = patient_id);

-- Doctor availability policies
create policy "doctor_availability_select_own"
on public.doctor_availability for select
using (auth.uid() = doctor_id);

create policy "doctor_availability_select_for_booking"
on public.doctor_availability for select
using (
  is_available = true
  and auth.uid() is not null
);

create policy "doctor_availability_insert_own"
on public.doctor_availability for insert
with check (auth.uid() = doctor_id);

create policy "doctor_availability_update_own"
on public.doctor_availability for update
using (auth.uid() = doctor_id)
with check (auth.uid() = doctor_id);

create policy "doctor_availability_delete_own"
on public.doctor_availability for delete
using (auth.uid() = doctor_id);

-- Chat thread policies
create policy "chat_threads_select_member"
on public.chat_threads for select
using (auth.uid() = patient_id or auth.uid() = doctor_id);

create policy "chat_threads_insert_member"
on public.chat_threads for insert
with check (
  (auth.uid() = patient_id or auth.uid() = doctor_id)
  and exists (
    select 1
    from public.appointments a
    where a.patient_id = chat_threads.patient_id
      and a.doctor_id = chat_threads.doctor_id
  )
);

create policy "chat_threads_update_member"
on public.chat_threads for update
using (auth.uid() = patient_id or auth.uid() = doctor_id)
with check (
  (auth.uid() = patient_id or auth.uid() = doctor_id)
  and exists (
    select 1
    from public.appointments a
    where a.patient_id = chat_threads.patient_id
      and a.doctor_id = chat_threads.doctor_id
  )
);

-- Chat message policies
create policy "chat_messages_select_member"
on public.chat_messages for select
using (
  exists (
    select 1 from public.chat_threads t
    where t.id = chat_messages.thread_id
      and (t.patient_id = auth.uid() or t.doctor_id = auth.uid())
  )
);

create policy "chat_messages_insert_member"
on public.chat_messages for insert
with check (
  auth.uid() = sender_id
  and exists (
    select 1 from public.chat_threads t
    where t.id = chat_messages.thread_id
      and (t.patient_id = auth.uid() or t.doctor_id = auth.uid())
      and exists (
        select 1
        from public.appointments a
        where a.patient_id = t.patient_id
          and a.doctor_id = t.doctor_id
      )
  )
);

-- Doctor notifications policies
create policy "doctor_notifications_select_own"
on public.doctor_notifications for select
using (auth.uid() = doctor_id);

create policy "doctor_notifications_insert_authenticated"
on public.doctor_notifications for insert
with check (auth.uid() is not null);

create policy "doctor_notifications_update_own"
on public.doctor_notifications for update
using (auth.uid() = doctor_id)
with check (auth.uid() = doctor_id);

-- Call session policies
create policy "call_sessions_select_participants"
on public.call_sessions for select
using (
  exists (
    select 1
    from public.appointments a
    where a.id = call_sessions.appointment_id
      and (a.patient_id = auth.uid() or a.doctor_id = auth.uid())
  )
);

create policy "call_sessions_insert_participants"
on public.call_sessions for insert
with check (
  exists (
    select 1
    from public.appointments a
    where a.id = call_sessions.appointment_id
      and (a.patient_id = auth.uid() or a.doctor_id = auth.uid())
  )
);

create policy "call_sessions_update_participants"
on public.call_sessions for update
using (
  exists (
    select 1
    from public.appointments a
    where a.id = call_sessions.appointment_id
      and (a.patient_id = auth.uid() or a.doctor_id = auth.uid())
  )
)
with check (
  exists (
    select 1
    from public.appointments a
    where a.id = call_sessions.appointment_id
      and (a.patient_id = auth.uid() or a.doctor_id = auth.uid())
  )
);

-- RPC: start/join a call, enforced by appointment time window
create or replace function public.request_call_session(
  p_appointment_id uuid,
  p_call_type text
)
returns jsonb
language plpgsql
as $$
declare
  appt public.appointments%rowtype;
  caller uuid := auth.uid();
  start_ts timestamptz;
  end_ts timestamptz;
  sess public.call_sessions%rowtype;
  now_ts timestamptz := now();
begin
  select * into appt from public.appointments where id = p_appointment_id;
  if appt.id is null then
    return jsonb_build_object('allowed', false, 'reason', 'Appointment not found');
  end if;

  if caller is null then
    return jsonb_build_object('allowed', false, 'reason', 'Not authenticated');
  end if;

  if appt.doctor_id is null then
    return jsonb_build_object('allowed', false, 'reason', 'Appointment missing doctor');
  end if;

  if caller != appt.patient_id and caller != appt.doctor_id then
    return jsonb_build_object('allowed', false, 'reason', 'Not authorized for this appointment');
  end if;

  start_ts := appt.appointment_start_at;
  end_ts := appt.appointment_end_at;
  if start_ts is null or end_ts is null then
    return jsonb_build_object('allowed', false, 'reason', 'Appointment time window not configured');
  end if;

  if now_ts < start_ts or now_ts > end_ts then
    return jsonb_build_object('allowed', false, 'reason', 'Outside appointment window');
  end if;

  select * into sess
  from public.call_sessions
  where appointment_id = p_appointment_id
    and call_type = p_call_type
    and status = 'active'
  limit 1;

  if sess.id is not null then
    return jsonb_build_object('allowed', true, 'session_id', sess.id);
  end if;

  insert into public.call_sessions (appointment_id, patient_id, doctor_id, call_type, status, started_at)
  values (p_appointment_id, appt.patient_id, appt.doctor_id, p_call_type, 'active', now_ts)
  returning * into sess;

  return jsonb_build_object('allowed', true, 'session_id', sess.id);
end;
$$;

create or replace function public.end_call_session(
  p_session_id uuid
)
returns void
language plpgsql
as $$
begin
  update public.call_sessions
  set status = 'ended',
      ended_at = now(),
      updated_at = now()
  where id = p_session_id;
end;
$$;

-- Helpful starter data for recommendations
insert into public.recommendations (patient_id, title, subtitle, icon, priority)
values
  (null, 'Aloe Vera Gel', 'Soothes irritation and hydrates skin', 'spa', 10),
  (null, 'Honey Compress', 'Natural antibacterial — use as a spot treatment', 'local_hospital', 8),
  (null, 'Oatmeal Bath', 'Relieves itching and calms inflammation', 'bathtub', 7),
  (null, 'Green Tea Compress', 'Antioxidant-rich, reduces redness', 'emoji_food_beverage', 6),
  (null, 'Cold Compress', 'Use to reduce swelling and redness', 'ac_unit', 5),
  (null, 'Daily Sunscreen', 'Protects skin and prevents pigmentation', 'shield', 9)
on conflict do nothing;
