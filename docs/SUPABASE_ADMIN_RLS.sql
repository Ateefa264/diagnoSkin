-- Admin access for complaints + profile names (run in Supabase SQL Editor)
-- Prerequisites: public.profiles has role in ('patient','doctor','admin') and complaints table exists.
--
-- 1) Creates is_admin() helper (SECURITY DEFINER avoids RLS recursion on profiles).
-- 2) Lets admins SELECT all complaints, UPDATE status, DELETE complaints.
-- 3) Lets admins SELECT profiles (to show complainant / doctor names on admin UI).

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

-- Complaints: admin policies
drop policy if exists "complaints_select_admin" on public.complaints;
create policy "complaints_select_admin"
on public.complaints for select
using (public.is_admin());

drop policy if exists "complaints_update_admin" on public.complaints;
create policy "complaints_update_admin"
on public.complaints for update
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "complaints_delete_admin" on public.complaints;
create policy "complaints_delete_admin"
on public.complaints for delete
using (public.is_admin());

-- Profiles: admins can read all rows (for complaint list/detail joins)
drop policy if exists "profiles_select_admin" on public.profiles;
create policy "profiles_select_admin"
on public.profiles for select
using (public.is_admin());

-- Appointments: admins can read all rows (dashboard + ratings by doctor)
drop policy if exists "appointments_select_admin" on public.appointments;
create policy "appointments_select_admin"
on public.appointments for select
using (public.is_admin());
