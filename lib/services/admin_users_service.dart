import 'package:supabase_flutter/supabase_flutter.dart';

/// List / block users for admins (`profiles.role = 'admin'`).
///
/// Run `docs/SUPABASE_ADMIN_RLS.sql` (admin can `SELECT` profiles).
/// For block/unblock UI + updates, run `docs/SUPABASE_PROFILES_BLOCKED_ADMIN_UPDATE.sql`
/// so `profiles.is_blocked` exists.
class AdminUsersService {
  AdminUsersService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static String? get _adminId => _client.auth.currentUser?.id;

  static bool _missingColumn(PostgrestException e, String column) {
    final msg = e.message.toLowerCase();
    final details = '${e.details}'.toLowerCase();
    return msg.contains(column) ||
        details.contains(column) ||
        e.code == 'PGRST204';
  }

  static List<Map<String, dynamic>> _normalizeRows(dynamic data) {
    final list = List<Map<String, dynamic>>.from(data as List);
    return list.map((row) {
      final m = Map<String, dynamic>.from(row);
      // Safe default if `is_blocked` column was not migrated yet.
      m['is_blocked'] = m['is_blocked'] == true;
      return m;
    }).toList();
  }

  /// Patients and doctors (excludes admins from the list).
  ///
  /// Requires your account's `profiles.role` = `admin` and `profiles_select_admin` RLS.
  static Future<List<Map<String, dynamic>>> fetchManagedUsers() async {
    try {
      final data = await _client
          .from('profiles')
          .select('id, full_name, email, role, is_blocked, created_at')
          .or('role.eq.patient,role.eq.doctor')
          .order('created_at', ascending: false);
      return _normalizeRows(data);
    } on PostgrestException catch (e) {
      if (_missingColumn(e, 'is_blocked')) {
        final data = await _client
            .from('profiles')
            .select('id, full_name, email, role, created_at')
            .or('role.eq.patient,role.eq.doctor')
            .order('created_at', ascending: false);
        return _normalizeRows(data);
      }
      rethrow;
    }
  }

  static Future<void> setUserBlocked({
    required String userId,
    required bool blocked,
  }) async {
    final adminId = _adminId;
    if (adminId != null && userId == adminId) {
      throw Exception('You cannot block your own admin account.');
    }
    await _client.from('profiles').update({
      'is_blocked': blocked,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', userId);
  }
}
