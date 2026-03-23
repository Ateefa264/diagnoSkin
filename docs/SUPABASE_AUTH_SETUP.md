# Supabase auth troubleshooting (diagnoSkin)

Project: [Supabase dashboard](https://supabase.com/dashboard/project/mgomitoalgydmqctostx)

## “Invalid login credentials” + no confirmation email

### 1. Use the correct **anon** key in the app

In **Project Settings → API**, copy the **`anon` `public`** key (often starts with `eyJ...`).

Paste it into `lib/config/supabase_config.dart` as `anonKey`.

If the key does not match this project, **every** sign-in and sign-up will fail or behave oddly.

### 2. Confirm email vs login

If **Authentication → Providers → Email → “Confirm email”** is **enabled**:

- The user **cannot log in** until they click the link in the email.
- Supabase often still returns a **generic** “Invalid login credentials” until the email is confirmed.
- Check **spam/junk** for mail from Supabase.

**For local testing**, you can turn **off** “Confirm email” — then users can sign in immediately after sign-up (no mail required).

### 3. Email not sending

- **Authentication → Logs** (or **Reports → Auth**): see if sign-up / mail errors appear.
- Default Supabase email has **rate limits** and can land in spam.
- For production, configure **custom SMTP** under **Project Settings → Auth** (optional).

### 4. Sign-up actually succeeding

After sign-up, the app shows a green message if the account was created but email confirmation is required.

If sign-up **throws** an error, the red snackbar shows the real reason (duplicate email, weak password policy, etc.).

### 5. Resend confirmation

On the **Log In** screen, use **“Resend confirmation email”** (email must be filled in). This calls `auth.resend` with `OtpType.signup`.

---

## No *new* confirmation emails (only old Supabase messages)

This usually means one of the following:

### 1. You already signed up with that email

Supabase **will not keep sending** “Confirm signup” for every tap on Sign up. If the user row already exists:

- **Sign up again** may show **“User already registered”** (no new email).
- **Fix:** In **[Authentication → Users](https://supabase.com/dashboard/project/mgomitoalgydmqctostx/auth/users)**:
  - **Option A:** Select the user → delete them → sign up again in the app (you should get **one** new email with the **updated** redirect URL from your app).
  - **Option B:** Leave the user and use **Log In** after you turn off email confirmation (below).

### 2. Unblock login without waiting for email (recommended for testing)

1. **[Authentication → Providers → Email](https://supabase.com/dashboard/project/mgomitoalgydmqctostx/auth/providers)**  
2. Turn **OFF** **“Confirm email”**.  
3. Try **Log In** with the same email + password you used at sign-up.

You do **not** need a new email if confirmation is off — the account can log in immediately.

### 3. Manually mark email as confirmed (keep “Confirm email” ON)

In **Authentication → Users**, open the user. In recent Supabase UIs you can confirm from the row menu, or run in **SQL Editor** (project owner only; be careful):

```sql
-- Replace with your email. Only for development/debugging.
update auth.users
set email_confirmed_at = coalesce(email_confirmed_at, now())
where email = 'your@email.com';
```

Then try **Log In** in the app.

### 4. Old email link still goes to localhost

Update **[Authentication → URL Configuration](https://supabase.com/dashboard/project/mgomitoalgydmqctostx/auth/url-configuration)**:

- **Site URL:** `https://mgomitoalgydmqctostx.supabase.co` (or your deployed app URL)  
- **Redirect URLs:** include the same URL.

**Old** emails in Gmail still contain **old** links; only **new** sign-up emails use the new redirect. So either confirm manually (above) or delete user + sign up again after fixing URLs.

### 5. Rate limits

Supabase limits how many auth emails it sends per hour. If you tapped “Resend” many times, wait or use manual confirmation (section 3).

---

**Security:** Never put the **service_role** secret key in the Flutter app — only the **anon** key.
