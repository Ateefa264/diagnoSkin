import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorDataService {
  DoctorDataService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static const String _missingTableCode = 'PGRST205';

  static String get _uid => _client.auth.currentUser!.id;

  static bool _isMissingTableError(Object error) {
    return error is PostgrestException && error.code == _missingTableCode;
  }

  static Future<Map<String, dynamic>?> fetchDoctorProfile() async {
    try {
      return await _client.from('profiles').select().eq('id', _uid).maybeSingle();
    } catch (e) {
      if (_isMissingTableError(e)) return null;
      rethrow;
    }
  }

  static Future<void> upsertDoctorProfile(Map<String, dynamic> payload) async {
    try {
      final sanitized = Map<String, dynamic>.from(payload)
        ..removeWhere((key, value) => value == null);
      sanitized['id'] = _uid;
      sanitized['role'] = 'doctor';
      sanitized['updated_at'] = DateTime.now().toIso8601String();
      await _client.from('profiles').upsert(sanitized, onConflict: 'id');
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchDoctorAppointments() async {
    try {
      final rows = await _client
          .from('appointments')
          .select()
          .eq('doctor_id', _uid)
          .order('appointment_date', ascending: true);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> updateAppointmentStatus({
    required String appointmentId,
    required String status,
  }) async {
    try {
      await _client
          .from('appointments')
          .update({'status': status, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', appointmentId)
          .eq('doctor_id', _uid);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> fetchDashboardData() async {
    final profile = await fetchDoctorProfile();
    final appointments = await fetchDoctorAppointments();
    final notifications = await fetchNotifications();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final todayAppointments = appointments.where((a) {
      final raw = a['appointment_date'];
      if (raw == null) return false;
      final dt = DateTime.tryParse(raw.toString());
      if (dt == null) return false;
      return dt.isAfter(today.subtract(const Duration(milliseconds: 1))) &&
          dt.isBefore(tomorrow);
    }).toList();

    final completed = appointments.where((a) => a['status'] == 'Completed').length;
    final upcoming = appointments.where((a) => a['status'] == 'Upcoming').length;

    return {
      'profile': profile,
      'appointments': appointments,
      'todayAppointments': todayAppointments,
      'stats': {
        'totalAppointments': appointments.length,
        'upcomingAppointments': upcoming,
        'completedAppointments': completed,
        'averageRating': _computeAverageRating(appointments),
        'unreadNotifications': notifications.where((n) => n['is_read'] != true).length,
      },
    };
  }

  static double _computeAverageRating(List<Map<String, dynamic>> appointments) {
    final ratings = appointments
        .map((a) => a['rating'])
        .where((r) => r is num)
        .cast<num>()
        .toList();
    if (ratings.isEmpty) return 0;
    final sum = ratings.fold<num>(0, (p, e) => p + e);
    return sum / ratings.length;
  }

  static Future<List<Map<String, dynamic>>> fetchAvailability() async {
    try {
      final rows = await _client
          .from('doctor_availability')
          .select()
          .eq('doctor_id', _uid)
          .order('day_of_week')
          .order('start_time');
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> upsertAvailability(Map<String, dynamic> payload) async {
    try {
      final sanitized = Map<String, dynamic>.from(payload)
        ..removeWhere((key, value) => value == null);
      sanitized['doctor_id'] = _uid;
      sanitized['updated_at'] = DateTime.now().toIso8601String();
      final id = sanitized['id'];
      if (id == null || (id is String && id.trim().isEmpty)) {
        sanitized.remove('id');
        await _client.from('doctor_availability').insert(sanitized);
      } else {
        await _client
            .from('doctor_availability')
            .update(sanitized..remove('id'))
            .eq('id', id)
            .eq('doctor_id', _uid);
      }
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchNotifications() async {
    try {
      final rows = await _client
          .from('doctor_notifications')
          .select()
          .eq('doctor_id', _uid)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> markNotificationRead(String id) async {
    try {
      await _client
          .from('doctor_notifications')
          .update({'is_read': true})
          .eq('id', id)
          .eq('doctor_id', _uid);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<void> markAllNotificationsRead() async {
    try {
      await _client
          .from('doctor_notifications')
          .update({'is_read': true})
          .eq('doctor_id', _uid)
          .eq('is_read', false);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchChatThreads() async {
    try {
      final rows = await _client
          .from('chat_threads')
          .select()
          .eq('doctor_id', _uid)
          .order('updated_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchChatMessages(String threadId) async {
    try {
      final rows = await _client
          .from('chat_messages')
          .select()
          .eq('thread_id', threadId)
          .order('created_at');
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> sendDoctorMessage({
    required String threadId,
    required String message,
  }) async {
    try {
      await _client.from('chat_messages').insert({
        'thread_id': threadId,
        'sender_id': _uid,
        'sender_role': 'doctor',
        'message': message.trim(),
      });
      await _client.from('chat_threads').update({
        'last_message': message.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', threadId).eq('doctor_id', _uid);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }
}
