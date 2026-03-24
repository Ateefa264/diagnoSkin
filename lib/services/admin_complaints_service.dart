import 'package:supabase_flutter/supabase_flutter.dart';

/// Fetches and mutates [complaints] for users whose [profiles.role] is `admin`.
///
/// Run `docs/SUPABASE_ADMIN_RLS.sql` in the Supabase SQL editor so RLS allows
/// these operations (anon key + logged-in admin session only).
class AdminComplaintsService {
  AdminComplaintsService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '${dt.year}-$m-$d';
    } catch (_) {
      return iso;
    }
  }

  static String _truncate(String text, int max) {
    final t = text.trim();
    if (t.length <= max) return t;
    return '${t.substring(0, max)}…';
  }

  /// Loads profiles for the given UUIDs (batch).
  static Future<Map<String, Map<String, dynamic>>> _loadProfiles(
    Set<String> ids,
  ) async {
    if (ids.isEmpty) return {};
    final list = ids.toList();
    final data = await _client
        .from('profiles')
        .select('id, full_name, email')
        .inFilter('id', list);
    final rows = List<Map<String, dynamic>>.from(data);
    return {
      for (final p in rows)
        if (p['id'] != null) p['id'].toString(): p,
    };
  }

  static Map<String, dynamic> _mergeRow(
    Map<String, dynamic> row,
    Map<String, Map<String, dynamic>> profilesById,
  ) {
    final patientId = row['patient_id']?.toString();
    final doctorId = row['doctor_id']?.toString();
    final patient = patientId != null ? profilesById[patientId] : null;
    final doctor =
        doctorId != null && doctorId.isNotEmpty ? profilesById[doctorId] : null;

    final desc = row['description']?.toString() ?? '';
    final category = row['category']?.toString() ?? '';
    final path = row['attachment_path']?.toString();
    final attachments = (path != null && path.isNotEmpty) ? [path] : <String>[];

    final doctorName = doctor == null
        ? null
        : (doctor['full_name']?.toString().trim().isNotEmpty == true
            ? doctor['full_name'] as String
            : null);

    return {
      'id': row['id']?.toString(),
      'userName': patient?['full_name']?.toString().trim().isNotEmpty == true
          ? patient!['full_name'] as String
          : 'Unknown',
      'userEmail': patient?['email']?.toString().trim().isNotEmpty == true
          ? patient!['email'] as String
          : '—',
      'doctorName': doctorName,
      'category': category,
      'description': desc,
      'status': row['status']?.toString() ?? 'Pending',
      'date': _formatDate(row['created_at']?.toString()),
      'attachments': attachments,
      'summary': '$category: ${_truncate(desc, 100)}',
    };
  }

  /// All complaints (newest first) with patient/doctor display fields.
  static Future<List<Map<String, dynamic>>> fetchComplaints() async {
    final raw = await _client
        .from('complaints')
        .select()
        .order('created_at', ascending: false);
    final rows = List<Map<String, dynamic>>.from(raw);

    final ids = <String>{};
    for (final r in rows) {
      final p = r['patient_id']?.toString();
      if (p != null && p.isNotEmpty) ids.add(p);
      final d = r['doctor_id']?.toString();
      if (d != null && d.isNotEmpty) ids.add(d);
    }

    final profiles = await _loadProfiles(ids);
    return rows.map((r) => _mergeRow(r, profiles)).toList();
  }

  /// Single complaint by UUID, or `null` if missing / not allowed.
  static Future<Map<String, dynamic>?> fetchComplaintById(String id) async {
    final row = await _client
        .from('complaints')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (row == null) return null;

    final map = Map<String, dynamic>.from(row);
    final ids = <String>{};
    final p = map['patient_id']?.toString();
    if (p != null && p.isNotEmpty) ids.add(p);
    final d = map['doctor_id']?.toString();
    if (d != null && d.isNotEmpty) ids.add(d);

    final profiles = await _loadProfiles(ids);
    return _mergeRow(map, profiles);
  }

  static Future<void> markResolved(String complaintId) async {
    await _client.from('complaints').update({
      'status': 'Resolved',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', complaintId);
  }

  static Future<void> deleteComplaint(String complaintId) async {
    await _client.from('complaints').delete().eq('id', complaintId);
  }
}
