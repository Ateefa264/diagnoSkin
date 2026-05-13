-- Run this in your Supabase SQL Editor to allow admins to create chat threads during approval

-- 1. chat_threads: allow admin to select, insert, and update
drop policy if exists "chat_threads_select_admin" on public.chat_threads;
create policy "chat_threads_select_admin"
on public.chat_threads for select
using (public.is_admin());

drop policy if exists "chat_threads_insert_admin" on public.chat_threads;
create policy "chat_threads_insert_admin"
on public.chat_threads for insert
with check (public.is_admin());

drop policy if exists "chat_threads_update_admin" on public.chat_threads;
create policy "chat_threads_update_admin"
on public.chat_threads for update
using (public.is_admin())
with check (public.is_admin());

-- 2. chats: allow admin to select, insert, and update
drop policy if exists "chats_select_admin" on public.chats;
create policy "chats_select_admin"
on public.chats for select
using (public.is_admin());

drop policy if exists "chats_insert_admin" on public.chats;
create policy "chats_insert_admin"
on public.chats for insert
with check (public.is_admin());

drop policy if exists "chats_update_admin" on public.chats;
create policy "chats_update_admin"
on public.chats for update
using (public.is_admin())
with check (public.is_admin());
