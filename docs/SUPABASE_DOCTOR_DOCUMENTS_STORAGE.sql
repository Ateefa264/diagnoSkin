-- Supabase Storage setup for doctor verification documents.
-- Run once in SQL Editor.

-- 1) Bucket (private by default)
insert into storage.buckets (id, name, public)
values ('doctor-documents', 'doctor-documents', false)
on conflict (id) do nothing;

-- 2) Policies on storage.objects
-- Doctors can upload/read only inside their own folder: <doctor_uuid>/...
-- Admins can read all files in this bucket.

drop policy if exists "doctor_docs_insert_own" on storage.objects;
create policy "doctor_docs_insert_own"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'doctor-documents'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "doctor_docs_select_own_or_admin" on storage.objects;
create policy "doctor_docs_select_own_or_admin"
on storage.objects for select
to authenticated
using (
  bucket_id = 'doctor-documents'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or exists (
      select 1
      from public.profiles p
      where p.id = auth.uid()
        and p.role = 'admin'
    )
  )
);

drop policy if exists "doctor_docs_update_own_or_admin" on storage.objects;
create policy "doctor_docs_update_own_or_admin"
on storage.objects for update
to authenticated
using (
  bucket_id = 'doctor-documents'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or exists (
      select 1
      from public.profiles p
      where p.id = auth.uid()
        and p.role = 'admin'
    )
  )
)
with check (
  bucket_id = 'doctor-documents'
);

drop policy if exists "doctor_docs_delete_own_or_admin" on storage.objects;
create policy "doctor_docs_delete_own_or_admin"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'doctor-documents'
  and (
    (storage.foldername(name))[1] = auth.uid()::text
    or exists (
      select 1
      from public.profiles p
      where p.id = auth.uid()
        and p.role = 'admin'
    )
  )
);
