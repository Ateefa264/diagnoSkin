-- ============================================================================
-- HOW TO RUN (Supabase Dashboard → SQL Editor → New query):
-- 1. Select EVERYTHING in this file from the next line down (the SQL only).
-- 2. Paste into the editor. Do NOT type the filename or any .sql path.
-- 3. Click Run.
--
-- Safe to run more than once (IF NOT EXISTS / CREATE OR REPLACE / DROP POLICY).
-- ============================================================================

-- Needed for the policy below (same definition as SUPABASE_ADMIN_RLS.sql).
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'admin'
  );
$$;

grant execute on function public.is_admin() to authenticated;

-- Admins can read all profiles (required for Manage users + complaint names)
drop policy if exists "profiles_select_admin" on public.profiles;
create policy "profiles_select_admin"
on public.profiles for select
using (public.is_admin());

-- Block flag for admin "Manage users" screen
alter table public.profiles
  add column if not exists is_blocked boolean not null default false;

comment on column public.profiles.is_blocked is 'When true, admin has blocked this account.';

-- Admins may update profiles (e.g. is_blocked). Client still uses anon key + JWT.
drop policy if exists "profiles_update_admin" on public.profiles;
create policy "profiles_update_admin"
on public.profiles for update
using (public.is_admin())
with check (public.is_admin());
