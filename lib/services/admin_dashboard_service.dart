import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardService {
  AdminDashboardService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static Future<int> fetchPendingApprovalsCount() async {
    final res = await _client
        .from('doctor_verifications')
        .select('id')
        .eq('status', 'pending')
        .count(CountOption.exact);
    return res.count;
  }

  static Future<int> fetchTotalUsersCount() async {
    final res = await _client
        .from('profiles')
        .select('id')
        .count(CountOption.exact);
    return res.count;
  }

  static Future<int> fetchVerifiedDoctorsCount() async {
    final res = await _client
        .from('doctor_verifications')
        .select('id')
        .eq('status', 'approved')
        .count(CountOption.exact);
    return res.count;
  }

  static Future<int> fetchPendingComplaintsCount() async {
    final res = await _client
        .from('complaints')
        .select('id')
        .eq('status', 'Pending')
        .count(CountOption.exact);
    return res.count;
  }

  /// Average star rating across all rated appointments (admin RLS).
  static Future<({double? average, int count})> fetchOverallRatingStats() async {
    final raw = await _client
        .from('appointments')
        .select('rating')
        .gte('rating', 1);
    final list = List<Map<String, dynamic>>.from(raw);
    if (list.isEmpty) return (average: null, count: 0);
    var sum = 0.0;
    for (final e in list) {
      final r = e['rating'];
      if (r is num) sum += r.toDouble();
    }
    return (average: sum / list.length, count: list.length);
  }
}
