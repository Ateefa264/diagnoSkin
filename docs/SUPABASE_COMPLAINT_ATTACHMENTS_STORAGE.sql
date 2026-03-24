-- Public bucket for complaint screenshots / images (URLs stored in complaints.attachment_path).
-- Run in Supabase SQL Editor after Storage is enabled.

insert into storage.buckets (id, name, public)
values ('complaint-attachments', 'complaint-attachments', true)
on conflict (id) do update set public = true;

drop policy if exists "complaint_attachments_public_read" on storage.objects;
create policy "complaint_attachments_public_read"
on storage.objects for select
to public
using (bucket_id = 'complaint-attachments');

drop policy if exists "complaint_attachments_insert_own" on storage.objects;
create policy "complaint_attachments_insert_own"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'complaint-attachments'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "complaint_attachments_update_own" on storage.objects;
create policy "complaint_attachments_update_own"
on storage.objects for update
to authenticated
using (
  bucket_id = 'complaint-attachments'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'complaint-attachments'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "complaint_attachments_delete_own" on storage.objects;
create policy "complaint_attachments_delete_own"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'complaint-attachments'
  and (storage.foldername(name))[1] = auth.uid()::text
);
