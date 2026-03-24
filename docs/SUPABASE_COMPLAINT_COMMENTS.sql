-- Complaint threads + doctor read access (run in Supabase SQL Editor on existing DBs)
-- Safe to re-run: uses IF NOT EXISTS / DROP IF EXISTS where applicable.

-- 0) Patient ↔ doctor can read each other's profile only when linked by a complaint
drop policy if exists "profiles_select_complaint_counterparty" on public.profiles;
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

-- 1) Doctors can list complaints where they are named
drop policy if exists "complaints_select_as_doctor" on public.complaints;
create policy "complaints_select_as_doctor"
on public.complaints for select
using (doctor_id is not null and doctor_id = auth.uid());

-- 2) Table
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

alter table public.complaint_comments enable row level security;

-- 3) Access helper (SECURITY DEFINER so it can read complaints under RLS)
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

-- 4) Fill display name / role from profiles on insert (participants need not read each other's profiles)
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

drop policy if exists "complaint_comments_select_participants" on public.complaint_comments;
create policy "complaint_comments_select_participants"
on public.complaint_comments for select
using (public.can_access_complaint(complaint_id));

drop policy if exists "complaint_comments_insert_participant" on public.complaint_comments;
create policy "complaint_comments_insert_participant"
on public.complaint_comments for insert
with check (
  author_id = auth.uid()
  and public.can_access_complaint(complaint_id)
);
