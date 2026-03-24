# Supabase SQL — run one step at a time

Open: **Supabase Dashboard** → your project → **SQL Editor** → **New query**.

For each step: **paste only that step’s gray box** → click **Run** → wait for **Success** → go to the next step.

---

## Before anything else (only if tables are missing)

If you **never** ran the main database setup, do this **once** (one big paste):

1. Open the file `SUPABASE_BACKEND_SCHEMA.sql` in your project folder.
2. Copy **the entire file**.
3. Paste in SQL Editor → **Run**.

If you already have tables like `profiles` and `complaints`, **skip** this.

---

## Step 1 — Helper function `is_admin()`

Tells Postgres whether the logged-in user is an admin (`profiles.role = 'admin'`).

```sql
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
```

---

## Step 2 — Allow logged-in users to call `is_admin()`

```sql
grant execute on function public.is_admin() to authenticated;
```

---

### Policies: create only (no `DROP` here)

Steps **3–6** and **9** use **`create policy` only** so nothing is removed if it already exists.

- **First time:** run the `create policy` block — it should succeed.
- **If Postgres says the policy already exists:** skip that step (you’re already set).
- **Later, if you need to change a policy:** in SQL Editor run  
  `drop policy "POLICY_NAME" on public.TABLE;`  
  then run the `create policy` block again (or use **Table Editor → policies** in Supabase).

---

## Step 3 — Admins can **see** all complaints

```sql
create policy "complaints_select_admin"
on public.complaints for select
using (public.is_admin());
```

---

## Step 4 — Admins can **update** complaints (e.g. mark resolved)

```sql
create policy "complaints_update_admin"
on public.complaints for update
using (public.is_admin())
with check (public.is_admin());
```

---

## Step 5 — Admins can **delete** complaints

```sql
create policy "complaints_delete_admin"
on public.complaints for delete
using (public.is_admin());
```

---

## Step 6 — Admins can **see** all user profiles (Manage users + names on complaints)

```sql
create policy "profiles_select_admin"
on public.profiles for select
using (public.is_admin());
```

---

## Step 7 — Add **blocked** flag on profiles

```sql
alter table public.profiles
  add column if not exists is_blocked boolean not null default false;
```

---

## Step 8 — (Optional) Comment on the column

```sql
comment on column public.profiles.is_blocked is 'When true, admin has blocked this account.';
```

---

## Step 9 — Admins can **update** profiles (block / unblock)

```sql
create policy "profiles_update_admin"
on public.profiles for update
using (public.is_admin())
with check (public.is_admin());
```

---

## Step 10 — Make **your** account an admin

1. In Supabase: **Authentication** → **Users** → copy your user’s **UUID**.
2. Replace `PASTE_YOUR_USER_UUID_HERE` below with that UUID (keep the quotes).

```sql
update public.profiles
set role = 'admin'
where id = 'PASTE_YOUR_USER_UUID_HERE';
```

3. Run.

---

## Quick check

- **Table Editor** → `profiles` → you should see `is_blocked`.
- Log in as that user in the app → open **Manage users** / **Complaints** as admin.

If a step errors, copy the **full error message** and check:
- Steps **3–5** need a `complaints` table (from main schema).
- Steps **6–9** need a `profiles` table.
- Step **10** fails if that UUID has no row in `profiles` — create/fix the profile first.
