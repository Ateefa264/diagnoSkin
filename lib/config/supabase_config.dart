/// Supabase project: diagnoSkin
/// Dashboard: https://supabase.com/dashboard/project/mgomitoalgydmqctostx
///
/// **Security:** Use only the **anon (public)** key in this app.
/// Never ship the **service_role** secret key in a mobile/web client — it bypasses RLS.
abstract final class SupabaseConfig {
  static const String url = 'https://mgomitoalgydmqctostx.supabase.co';

  /// Where the browser goes after the user taps "Confirm email" in Gmail.
  /// Must match **Site URL** or be listed under **Redirect URLs** in Supabase
  /// (Authentication → URL Configuration). Do **not** use localhost for
  /// mobile — the phone has no dev server, so you get ERR_CONNECTION_REFUSED.
  static const String emailRedirectUrl = 'https://mgomitoalgydmqctostx.supabase.co';

  /// Public **anon** key from Supabase: **Project Settings → API → Project API keys**
  /// → `anon` / `public` (often a long string starting with `eyJ...`).
  ///
  /// If login/signup always fails, paste the exact **anon public** key from the
  /// dashboard here — it must match your project `mgomitoalgydmqctostx`.
  static const String anonKey =
      'sb_publishable_C5s3ZVm01FlMDJBiMSHe0g_CGywP9Kj';

  /// Metadata keys stored on the auth user at signup.
  static const String metaFullName = 'full_name';
  static const String metaPhone = 'phone';
  static const String metaRole = 'role';

  static const String rolePatient = 'patient';
  static const String roleDoctor = 'doctor';
  static const String roleAdmin = 'admin';
}
