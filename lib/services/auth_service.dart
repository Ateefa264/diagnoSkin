import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import 'dart:typed_data';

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
    if (r is String) return r.trim().toLowerCase();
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

  static bool _isMissingTableError(Object error) {
    return error is PostgrestException && error.code == 'PGRST205';
  }

  static String _nameFromEmail(String? email) {
    final localPart = (email ?? '').split('@').first.trim();
    if (localPart.isEmpty) return 'Doctor';
    final cleaned = localPart.replaceAll(RegExp(r'[._\-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'Doctor';
    return cleaned
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map(
          (w) =>
              '${w[0].toUpperCase()}${w.length > 1 ? w.substring(1).toLowerCase() : ''}',
        )
        .join(' ');
  }

  /// Best-effort profile sync for current auth user.
  /// Keeps DB role/email/phone aligned with auth metadata.
  static Future<void> ensureProfileForUser(User user) async {
    final roleFromMeta = roleFromUser(user);
    final fullName = user.userMetadata?[SupabaseConfig.metaFullName];
    final phone = user.userMetadata?[SupabaseConfig.metaPhone];
    final resolvedName = fullName is String && fullName.trim().isNotEmpty
        ? fullName.trim()
        : _nameFromEmail(user.email);

    // Important: do not blindly default role to "patient" on login.
    // If metadata has no role (common for manually edited admin rows),
    // preserve the existing DB role.
    String? existingRole;
    try {
      final existing = await _client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      final dbRole = existing?['role'];
      if (dbRole is String && dbRole.isNotEmpty) {
        existingRole = dbRole.trim().toLowerCase();
      }
    } catch (e) {
      if (!_isMissingTableError(e)) rethrow;
    }
    final resolvedRole = (existingRole ??
        ((roleFromMeta != null && roleFromMeta.isNotEmpty)
            ? roleFromMeta
            : SupabaseConfig.rolePatient))
        .trim()
        .toLowerCase();

    final payload = <String, dynamic>{
      'id': user.id,
      'role': resolvedRole,
      'email': user.email,
      'full_name': resolvedName,
      'phone': phone is String ? phone : null,
      'updated_at': DateTime.now().toIso8601String(),
    };

    try {
      await _client.from('profiles').upsert(payload, onConflict: 'id');
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  /// Reads role from DB profile first, then falls back to auth metadata.
  static Future<String?> resolveRole(User user) async {
    try {
      final row = await _client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      final role = row?['role'];
      if (role is String && role.isNotEmpty) {
        return role.trim().toLowerCase();
      }
    } catch (e) {
      if (!_isMissingTableError(e)) rethrow;
    }
    return roleFromUser(user);
  }

  /// Stores doctor verification payload for admin review screen backend.
  static Future<void> ensureDoctorVerificationRecord(User user) async {
    if ((await resolveRole(user)) != SupabaseConfig.roleDoctor) return;

    final meta = user.userMetadata ?? <String, dynamic>{};
    final payload = <String, dynamic>{
      'doctor_id': user.id,
      'email': user.email,
      'cnic': meta['cnic'],
      'phone': meta[SupabaseConfig.metaPhone],
      'gender': meta['gender'],
      'medical_license_file': meta['medical_license_file'],
      'degree_certificate_file': meta['degree_certificate_file'],
      'cnic_document_file': meta['cnic_document_file'],
      'specialization_certificate_file': meta['specialization_certificate_file'],
      'has_specialization': meta['has_specialization'] == true,
      'status': 'pending',
      'updated_at': DateTime.now().toIso8601String(),
    };

    try {
      await _client
          .from('doctor_verifications')
          .upsert(payload, onConflict: 'doctor_id');
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static const String _doctorDocsBucket = 'doctor-documents';

  /// Uploads one doctor document and returns its storage path.
  static Future<String> uploadDoctorDocument({
    required String doctorId,
    required String docType,
    required String fileName,
    required Uint8List bytes,
  }) async {
    final ext = fileName.contains('.') ? '.${fileName.split('.').last}' : '';
    final safeType = docType.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final path =
        '$doctorId/$safeType-${DateTime.now().millisecondsSinceEpoch}$ext';
    await _client.storage
        .from(_doctorDocsBucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
    return path;
  }

  /// Upserts doctor verification using explicit values (instead of metadata).
  static Future<void> upsertDoctorVerificationRecord({
    required String doctorId,
    required String? email,
    required String cnic,
    required String phone,
    required String gender,
    required String medicalLicenseFile,
    required String degreeCertificateFile,
    required String cnicDocumentFile,
    required bool hasSpecialization,
    String? specializationCertificateFile,
    String status = 'pending',
  }) async {
    final payload = <String, dynamic>{
      'doctor_id': doctorId,
      'email': email,
      'cnic': cnic,
      'phone': phone,
      'gender': gender,
      'medical_license_file': medicalLicenseFile,
      'degree_certificate_file': degreeCertificateFile,
      'cnic_document_file': cnicDocumentFile,
      'specialization_certificate_file': specializationCertificateFile,
      'has_specialization': hasSpecialization,
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    };
    await _client.from('doctor_verifications').upsert(payload, onConflict: 'doctor_id');
  }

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
    required String medicalLicenseFile,
    required String degreeCertificateFile,
    required String cnicDocumentFile,
    required bool hasSpecialization,
    String? specializationCertificateFile,
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: SupabaseConfig.emailRedirectUrl,
      data: {
        'cnic': cnic.trim(),
        SupabaseConfig.metaPhone: phone.trim(),
        'gender': gender,
        SupabaseConfig.metaFullName: _nameFromEmail(email),
        SupabaseConfig.metaRole: SupabaseConfig.roleDoctor,
        'medical_license_file': medicalLicenseFile,
        'degree_certificate_file': degreeCertificateFile,
        'cnic_document_file': cnicDocumentFile,
        'has_specialization': hasSpecialization,
        'specialization_certificate_file': specializationCertificateFile,
      },
    );
  }
}
