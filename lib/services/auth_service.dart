import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class AuthService {
  AuthService._();

  static final SupabaseClient _client = Supabase.instance.client;

  /// Returns a friendly message for common auth errors.
  static String mapAuthError(Object error) {
    if (error is AuthException) {
      final msg = error.message;
      final lower = msg.toLowerCase();

      // Supabase often uses the same message for wrong password AND unconfirmed email.
      if (lower.contains('invalid login') ||
          lower.contains('invalid credentials')) {
        return 'Invalid email or password — or your email is not confirmed yet. '
            'Check spam, tap “Resend confirmation email” below, or ask your '
            'admin to disable “Confirm email” in Supabase for testing.';
      }
      if (lower.contains('email not confirmed') ||
          lower.contains('not confirmed')) {
        return 'Please confirm your email first (check inbox/spam), or use '
            '“Resend confirmation email” on this screen.';
      }
      // Sign-up again with same email — Supabase does not send a fresh signup email.
      if (lower.contains('already registered') ||
          lower.contains('already been registered') ||
          lower.contains('user already exists')) {
        return 'This email is already registered. Use Log In, or in Supabase '
            'Dashboard → Authentication → Users: delete this user and sign up '
            'again if you need a new confirmation email.';
      }
      if (lower.contains('rate limit') ||
          lower.contains('too many') ||
          lower.contains('email rate limit')) {
        return 'Supabase email rate limit (set on the server — not in this app). '
            'Wait ~1 hour, OR turn OFF “Confirm email” in Supabase → '
            'Authentication → Providers → Email so no mails are sent while testing.';
      }
      return msg;
    }
    return error.toString();
  }

  /// Resend the signup confirmation link (only works if "Confirm email" is on).
  static Future<void> resendSignupConfirmation(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
    );
  }

  /// Role from JWT user metadata (`raw_user_meta_data` in Supabase).
  static String? roleFromUser(User? user) {
    final meta = user?.userMetadata;
    if (meta == null) return null;
    final r = meta[SupabaseConfig.metaRole];
    if (r is String) return r;
    return null;
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<void> signOut() => _client.auth.signOut();

  /// Patient signup (user flow).
  static Future<AuthResponse> signUpPatient({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: SupabaseConfig.emailRedirectUrl,
      data: {
        SupabaseConfig.metaFullName: fullName.trim(),
        SupabaseConfig.metaPhone: phone.trim(),
        SupabaseConfig.metaRole: SupabaseConfig.rolePatient,
      },
    );
  }

  /// Doctor signup — sets `role: doctor` so login works with Doctor toggle.
  static Future<AuthResponse> signUpDoctor({
    required String email,
    required String password,
    required String cnic,
    required String phone,
    required String gender,
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: SupabaseConfig.emailRedirectUrl,
      data: {
        'cnic': cnic.trim(),
        SupabaseConfig.metaPhone: phone.trim(),
        'gender': gender,
        SupabaseConfig.metaRole: SupabaseConfig.roleDoctor,
      },
    );
  }
}
