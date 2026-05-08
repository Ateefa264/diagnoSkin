-- Video Calling Setup
-- Run in Supabase SQL Editor

-- 1. Create the calls table
create table if not exists public.calls (
  id uuid primary key default gen_random_uuid(),
  caller_id uuid not null references auth.users(id) on delete cascade,
  receiver_id uuid not null references auth.users(id) on delete cascade,
  channel_name text not null,
  status text not null default 'ringing' check (status in ('ringing', 'accepted', 'ended', 'rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2. Enable RLS
alter table public.calls enable row level security;

-- 3. RLS Policies

-- Users can see calls where they are either the caller or the receiver
create policy "calls_select_member"
on public.calls for select
using (auth.uid() = caller_id or auth.uid() = receiver_id);

-- Anyone authenticated can initiate a call (insert)
create policy "calls_insert_authenticated"
on public.calls for insert
with check (auth.uid() = caller_id);

-- Members can update the status of their calls
create policy "calls_update_member"
on public.calls for update
using (auth.uid() = caller_id or auth.uid() = receiver_id)
with check (auth.uid() = caller_id or auth.uid() = receiver_id);

-- 4. Realtime configuration
-- Ensure the calls table is in the supabase_realtime publication
-- Note: This might need to be run by a superuser or via the dashboard
alter publication supabase_realtime add table calls;
