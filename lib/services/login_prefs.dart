import 'package:shared_preferences/shared_preferences.dart';

/// Non-sensitive UX prefs (email hint). Session persistence is handled by Supabase.
class LoginPrefs {
  LoginPrefs._();

  static const _keyEmail = 'last_login_email';
  static const _keyDoctorToggle = 'last_login_doctor_toggle';

  static Future<void> saveLoginFormHints({
    required String email,
    required bool doctorToggle,
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_keyEmail, email.trim());
    await p.setBool(_keyDoctorToggle, doctorToggle);
  }

  static Future<String?> getSavedEmail() async {
    final p = await SharedPreferences.getInstance();
    final e = p.getString(_keyEmail)?.trim();
    return e != null && e.isNotEmpty ? e : null;
  }

  static Future<bool> getSavedDoctorToggle() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(_keyDoctorToggle) ?? false;
  }

  static Future<void> clearSavedHints() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_keyEmail);
    await p.remove(_keyDoctorToggle);
  }
}
