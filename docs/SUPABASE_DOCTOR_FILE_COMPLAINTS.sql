-- Run in Supabase SQL Editor after SUPABASE_BACKEND_SCHEMA (or your live project).
-- Adds complainant_id so doctors can file complaints about patients they've seen (appointments),
-- while keeping "complaints about me" vs "complaints I filed" distinct.

alter table public.complaints
  add column if not exists complainant_id uuid references auth.users(id) on delete cascade;

update public.complaints
set complainant_id = patient_id
where complainant_id is null;

-- Require column once backfilled (skip this line if update still leaves nulls — fix data first)
alter table public.complaints
  alter column complainant_id set not null;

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

drop policy if exists "complaints_select_own" on public.complaints;
drop policy if exists "complaints_insert_own" on public.complaints;
drop policy if exists "complaints_update_own" on public.complaints;
drop policy if exists "complaints_select_as_doctor" on public.complaints;
drop policy if exists "complaints_insert_as_doctor" on public.complaints;

-- Filer sees complaints they filed; patients also see complaints others filed about them
create policy "complaints_select_own"
on public.complaints for select
using (
  complainant_id = auth.uid()
  or (
    patient_id = auth.uid()
    and complainant_id is distinct from patient_id
  )
);

-- Patient files: subject row is the patient (auth user)
create policy "complaints_insert_own"
on public.complaints for insert
with check (patient_id = auth.uid());

-- Doctor files: must name self as doctor and patient must have an appointment with this doctor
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

-- Complaints from patients naming this doctor (not the doctor's own filings)
create policy "complaints_select_as_doctor"
on public.complaints for select
using (
  doctor_id = auth.uid()
  and complainant_id is distinct from doctor_id
);
