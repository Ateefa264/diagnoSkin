-- Run this in your Supabase SQL Editor to FIX the admin appointments visibility

-- 1. Ensure the is_admin function exists and is correct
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

-- 2. Grant SELECT access to admins for the appointments table
drop policy if exists "appointments_select_admin" on public.appointments;
create policy "appointments_select_admin"
on public.appointments for select
using (public.is_admin());

-- 3. Grant UPDATE access to admins for the appointments table
drop policy if exists "appointments_update_admin" on public.appointments;
create policy "appointments_update_admin"
on public.appointments for update
using (public.is_admin())
with check (public.is_admin());
