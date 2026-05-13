-- Run this in your Supabase SQL Editor to allow admins to update appointments (approve/reject payments)

drop policy if exists "appointments_update_admin" on public.appointments;
create policy "appointments_update_admin"
on public.appointments for update
using (public.is_admin())
with check (public.is_admin());
