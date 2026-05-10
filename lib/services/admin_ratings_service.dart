import 'package:supabase_flutter/supabase_flutter.dart';

/// Loads appointment ratings for admin (`profiles.role = admin`).
/// Requires `docs/SUPABASE_ADMIN_RLS.sql` including `appointments_select_admin`.
class AdminRatingsService {
  AdminRatingsService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static const String _missingTableCode = 'PGRST205';

  static bool _isMissingTableError(Object error) {
    return error is PostgrestException && error.code == _missingTableCode;
  }

  static int _starsFromRow(dynamic rating) {
    if (rating == null) return 0;
    if (rating is int) return rating;
    if (rating is num) return rating.round();
    return int.tryParse(rating.toString()) ?? 0;
  }

  static String _formatShortDate(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '${dt.year}-$m-$d';
    } catch (_) {
      return iso;
    }
  }

  static String _patientLabel(Map<String, dynamic> r) {
    final name = r['patient_name']?.toString().trim();
    if (name != null && name.isNotEmpty) return name;
    final id = r['patient_id']?.toString() ?? '';
    if (id.length >= 8) return 'Patient …${id.substring(id.length - 8)}';
    return id.isEmpty ? 'Patient' : id;
  }

  /// All appointments with a saved rating (1–5), newest first.
  static Future<List<Map<String, dynamic>>> fetchRatedAppointments() async {
    try {
      final raw = await _client
          .from('appointments')
          .select(
            'id, doctor_id, doctor_name, patient_id, patient_name, rating, '
            'rating_comment, appointment_date, appointment_time, type, status, '
            'updated_at',
          )
          .gte('rating', 1)
          .order('updated_at', ascending: false);
      return List<Map<String, dynamic>>.from(raw);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  /// Builds per-doctor averages from full appointment rows (same as [fetchRatedAppointments]).
  static Map<String, Map<String, dynamic>> doctorStatsFromAppointmentRows(
    List<Map<String, dynamic>> rows,
  ) {
    final acc = <String, List<num>>{};
    final names = <String, String>{};

    for (final r in rows) {
      final id = r['doctor_id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final rt = r['rating'];
      num? ratingVal;
      if (rt is num) {
        ratingVal = rt;
      } else if (rt != null) {
        ratingVal = num.tryParse(rt.toString());
      }
      if (ratingVal == null) continue;
      
      acc.putIfAbsent(id, () => []).add(ratingVal);
      final dn = r['doctor_name']?.toString().trim();
      if (dn != null && dn.isNotEmpty) names[id] = dn;
    }

    return {
      for (final e in acc.entries)
        e.key: {
          'average':
              e.value.fold<double>(0, (a, b) => a + b.toDouble()) /
              e.value.length,
          'count': e.value.length,
          if (names[e.key] != null) 'doctor_name': names[e.key],
        },
    };
  }

  /// doctorId -> { average: double, count: int, doctor_name?: String }
  static Future<Map<String, Map<String, dynamic>>> fetchDoctorRatingStats() async {
    try {
      final raw = await _client
          .from('appointments')
          .select('doctor_id, doctor_name, rating')
          .gte('rating', 1);
      return doctorStatsFromAppointmentRows(
        List<Map<String, dynamic>>.from(raw),
      );
    } catch (e) {
      if (_isMissingTableError(e)) return {};
      rethrow;
    }
  }

  /// Shapes a row for [AdminRatingsScreen] list cards.
  static Map<String, dynamic> mapRowForListCard(Map<String, dynamic> r) {
    final type = r['type']?.toString();
    final time = r['appointment_time']?.toString();
    final bits = <String>[];
    if (type != null && type.isNotEmpty) bits.add(type);
    if (time != null && time.isNotEmpty) bits.add(time);
    final subtitle =
        bits.isEmpty ? 'Completed consultation' : bits.join(' · ');

    final dn = r['doctor_name']?.toString().trim();
    final comment = r['rating_comment']?.toString().trim();
    return {
      'doctorName': (dn != null && dn.isNotEmpty) ? dn : 'Doctor',
      'rating': _starsFromRow(r['rating']),
      'patientLabel': _patientLabel(r),
      'dateLabel': _formatShortDate(
        r['updated_at']?.toString() ?? r['appointment_date']?.toString(),
      ),
      'subtitle': subtitle,
      if (comment != null && comment.isNotEmpty) 'comment': comment,
    };
  }

  /// Sorted list of { doctorId, doctorName, average, count } for summary UI.
  static List<Map<String, dynamic>> doctorSummariesFromStats(
    Map<String, Map<String, dynamic>> stats,
  ) {
    final out = stats.entries.map((e) {
      final m = e.value;
      final avg = m['average'];
      final count = m['count'];
      final name = m['doctor_name']?.toString().trim();
      return {
        'doctorId': e.key,
        'doctorName': (name != null && name.isNotEmpty) ? name : 'Doctor',
        'average': avg is num ? avg.toDouble() : 0.0,
        'count': count is int ? count : int.tryParse('$count') ?? 0,
      };
    }).toList();
    out.sort(
      (a, b) => (a['doctorName'] as String).compareTo(b['doctorName'] as String),
    );
    return out;
  }
}
