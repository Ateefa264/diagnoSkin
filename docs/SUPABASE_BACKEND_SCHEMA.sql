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
  doctor_name text,
  specialty text,
  appointment_date timestamptz not null,
  appointment_time text,
  type text,
  status text not null default 'Upcoming' check (status in ('Upcoming', 'Completed', 'Cancelled')),
  price numeric(10,2) default 0,
  rating integer check (rating between 1 and 5),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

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

-- Enable RLS
alter table public.profiles enable row level security;
alter table public.journal_entries enable row level security;
alter table public.reminders enable row level security;
alter table public.scan_history enable row level security;
alter table public.appointments enable row level security;
alter table public.recommendations enable row level security;
alter table public.complaints enable row level security;
alter table public.chats enable row level security;
alter table public.ai_chat_history enable row level security;

-- Drop existing policies (idempotent)
drop policy if exists "profiles_select_own" on public.profiles;
drop policy if exists "profiles_update_own" on public.profiles;
drop policy if exists "profiles_insert_own" on public.profiles;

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

drop policy if exists "recommendations_select_for_patient" on public.recommendations;

drop policy if exists "complaints_select_own" on public.complaints;
drop policy if exists "complaints_insert_own" on public.complaints;
drop policy if exists "complaints_update_own" on public.complaints;

drop policy if exists "chats_select_own" on public.chats;
drop policy if exists "chats_insert_own" on public.chats;
drop policy if exists "chats_update_own" on public.chats;

drop policy if exists "ai_chat_history_select_own" on public.ai_chat_history;
drop policy if exists "ai_chat_history_insert_own" on public.ai_chat_history;

-- Profiles policies
create policy "profiles_select_own"
on public.profiles for select
using (auth.uid() = id or role = 'doctor');

create policy "profiles_update_own"
on public.profiles for update
using (auth.uid() = id)
with check (auth.uid() = id);

create policy "profiles_insert_own"
on public.profiles for insert
with check (auth.uid() = id);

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

-- Recommendations policy
create policy "recommendations_select_for_patient"
on public.recommendations for select
using (patient_id is null or patient_id = auth.uid());

-- Complaints policies
create policy "complaints_select_own"
on public.complaints for select
using (auth.uid() = patient_id);

create policy "complaints_insert_own"
on public.complaints for insert
with check (auth.uid() = patient_id);

create policy "complaints_update_own"
on public.complaints for update
using (auth.uid() = patient_id)
with check (auth.uid() = patient_id);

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
