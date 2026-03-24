import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDoctorVerificationService {
  AdminDoctorVerificationService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static const String _doctorDocsBucket = 'doctor-documents';

  static Future<List<Map<String, dynamic>>> fetchPendingDoctors() async {
    final raw = await _client
        .from('doctor_verifications')
        .select()
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    final rows = List<Map<String, dynamic>>.from(raw);

    final ids = <String>{};
    for (final row in rows) {
      final id = row['doctor_id']?.toString();
      if (id != null && id.isNotEmpty) ids.add(id);
    }

    final profiles = await _profilesByIds(ids.toList());
    return rows.map((row) {
      final doctorId = row['doctor_id']?.toString() ?? '';
      final profile = profiles[doctorId];
      final fullName = profile?['full_name']?.toString();
      return {
        'doctor_id': doctorId,
        'name': (fullName != null && fullName.trim().isNotEmpty)
            ? fullName
            : (row['email']?.toString() ?? 'Doctor'),
        'specialization': profile?['specialization']?.toString() ?? '—',
        'license': row['medical_license_file']?.toString() ?? '—',
        'phone': row['phone']?.toString() ?? (profile?['phone']?.toString() ?? '—'),
        'created_at': row['created_at']?.toString(),
      };
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> fetchVerifiedDoctors() async {
    final raw = await _client
        .from('doctor_verifications')
        .select()
        .eq('status', 'approved')
        .order('updated_at', ascending: false);
    final rows = List<Map<String, dynamic>>.from(raw);

    final ids = <String>{};
    for (final row in rows) {
      final id = row['doctor_id']?.toString();
      if (id != null && id.isNotEmpty) ids.add(id);
    }

    final profiles = await _profilesByIds(ids.toList());
    return rows.map((row) {
      final doctorId = row['doctor_id']?.toString() ?? '';
      final profile = profiles[doctorId];
      final fullName = profile?['full_name']?.toString();
      return {
        'doctor_id': doctorId,
        'name': (fullName != null && fullName.trim().isNotEmpty)
            ? fullName
            : (row['email']?.toString() ?? 'Doctor'),
        'specialization': profile?['specialization']?.toString() ?? '—',
        'license': row['medical_license_file']?.toString() ?? '—',
        'phone': row['phone']?.toString() ?? (profile?['phone']?.toString() ?? '—'),
        'updated_at': row['updated_at']?.toString(),
      };
    }).toList();
  }

  static Future<Map<String, dynamic>?> fetchDoctorReviewDetails(
    String doctorId,
  ) async {
    final verification = await _client
        .from('doctor_verifications')
        .select()
        .eq('doctor_id', doctorId)
        .maybeSingle();
    if (verification == null) return null;

    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', doctorId)
        .maybeSingle();

    final v = Map<String, dynamic>.from(verification);
    final p = profile == null ? <String, dynamic>{} : Map<String, dynamic>.from(profile);
    final medicalPath = v['medical_license_file']?.toString();
    final degreePath = v['degree_certificate_file']?.toString();
    final cnicPath = v['cnic_document_file']?.toString();
    final specPath = v['specialization_certificate_file']?.toString();

    return {
      'doctorId': doctorId,
      'name': p['full_name']?.toString() ?? v['email']?.toString() ?? 'Doctor',
      'email': v['email']?.toString() ?? p['email']?.toString() ?? '—',
      'phone': v['phone']?.toString() ?? p['phone']?.toString() ?? '—',
      'gender': v['gender']?.toString() ?? p['gender']?.toString() ?? '—',
      'specialization': p['specialization']?.toString() ?? '—',
      'cnic': v['cnic']?.toString() ?? '—',
      'status': v['status']?.toString() ?? 'pending',
      'createdAt': v['created_at']?.toString() ?? '',
      'medicalLicenseFile': medicalPath,
      'degreeCertificateFile': degreePath,
      'cnicDocumentFile': cnicPath,
      'specializationCertificateFile': specPath,
      'medicalLicenseUrl': await _resolveDocUrl(medicalPath),
      'degreeCertificateUrl': await _resolveDocUrl(degreePath),
      'cnicDocumentUrl': await _resolveDocUrl(cnicPath),
      'specializationCertificateUrl': await _resolveDocUrl(specPath),
      'hasSpecialization': v['has_specialization'] == true,
      'address': p['address']?.toString() ?? '—',
    };
  }

  static Future<void> updateVerificationStatus({
    required String doctorId,
    required String status,
  }) async {
    await _client.from('doctor_verifications').update({
      'status': status,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('doctor_id', doctorId);
  }

  static Future<Map<String, Map<String, dynamic>>> _profilesByIds(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return {};
    final raw = await _client
        .from('profiles')
        .select('id, full_name, phone, specialization')
        .inFilter('id', ids);
    final rows = List<Map<String, dynamic>>.from(raw);
    return {
      for (final row in rows)
        if (row['id'] != null) row['id'].toString(): row,
    };
  }

  static Future<String?> _resolveDocUrl(String? path) async {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    try {
      return await _client.storage.from(_doctorDocsBucket).createSignedUrl(
            path,
            60 * 60,
          );
    } catch (_) {
      return path;
    }
  }
}
