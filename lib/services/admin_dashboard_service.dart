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

  static Future<int> fetchPendingPaymentsCount() async {
    final res = await _client
        .from('appointments')
        .select('id')
        .eq('payment_status', 'Pending Payment')
        .count(CountOption.exact);
    return res.count;
  }

  static Future<({double? average, int count})> fetchOverallRatingStats() async {
    final raw = await _client
        .from('appointments')
        .select('rating')
        .not('rating', 'is', null);
    
    if (raw == null || raw is! List) return (average: null, count: 0);
    
    var sum = 0.0;
    var count = 0;
    
    for (final e in raw) {
      if (e is Map) {
        final r = e['rating'];
        if (r is num && r >= 1) {
          sum += r.toDouble();
          count++;
        } else if (r != null) {
          final parsed = double.tryParse(r.toString());
          if (parsed != null && parsed >= 1) {
            sum += parsed;
            count++;
          }
        }
      }
    }
    
    if (count == 0) return (average: null, count: 0);
    return (average: sum / count, count: count);
  }
}
