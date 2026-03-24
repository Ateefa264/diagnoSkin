import 'package:supabase_flutter/supabase_flutter.dart';

class ComplaintCommentsService {
  ComplaintCommentsService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static const String _missingTableCode = 'PGRST205';

  static String get _uid => _client.auth.currentUser!.id;

  static bool _isMissingTableError(Object error) {
    return error is PostgrestException && error.code == _missingTableCode;
  }

  static String _formatWhen(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      final mo = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '${dt.year}-$mo-$d $h:$m';
    } catch (_) {
      return iso;
    }
  }

  static String _roleLabel(String? role) {
    switch (role) {
      case 'doctor':
        return 'Doctor';
      case 'admin':
        return 'Admin';
      case 'patient':
      default:
        return 'Patient';
    }
  }

  static Future<List<Map<String, dynamic>>> fetchComments(
    String complaintId,
  ) async {
    try {
      final raw = await _client
          .from('complaint_comments')
          .select()
          .eq('complaint_id', complaintId)
          .order('created_at', ascending: true);
      final rows = List<Map<String, dynamic>>.from(raw);
      return rows.map((r) {
        final aid = r['author_id']?.toString() ?? '';
        final role = r['author_role']?.toString();
        final name = (r['author_display_name']?.toString().trim().isNotEmpty ==
                true)
            ? r['author_display_name'].toString()
            : 'User';
        return {
          'id': r['id']?.toString(),
          'body': r['body']?.toString() ?? '',
          'when': _formatWhen(r['created_at']?.toString()),
          'authorName': name,
          'roleLabel': _roleLabel(role),
          'isMine': aid == _uid,
        };
      }).toList();
    } catch (e) {
      if (_isMissingTableError(e)) {
        throw Exception(
          'complaint_comments table is missing. Run docs/SUPABASE_COMPLAINT_COMMENTS.sql in Supabase.',
        );
      }
      rethrow;
    }
  }

  static Future<void> addComment({
    required String complaintId,
    required String body,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;
    try {
      await _client.from('complaint_comments').insert({
        'complaint_id': complaintId,
        'author_id': _uid,
        'body': trimmed,
      });
    } catch (e) {
      if (_isMissingTableError(e)) {
        throw Exception(
          'complaint_comments table is missing. Run docs/SUPABASE_COMPLAINT_COMMENTS.sql in Supabase.',
        );
      }
      rethrow;
    }
  }
}
