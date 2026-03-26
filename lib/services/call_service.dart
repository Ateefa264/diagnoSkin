import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

class CallService {
  CallService._();

  static final SupabaseClient _client = Supabase.instance.client;

  /// Requests (or returns an existing) call session for an appointment.
  /// The backend enforces that `now()` is within `appointments.appointment_start_at`
  /// and `appointments.appointment_end_at`.
  static Future<Map<String, dynamic>> requestCallSession({
    required String appointmentId,
    required String callType, // 'voice' | 'video'
  }) async {
    final id = appointmentId.trim();
    final type = callType.trim();
    if (id.isEmpty) {
      return {'allowed': false, 'reason': 'Missing appointment id'};
    }

    try {
      final raw = await _client.rpc(
        'request_call_session',
        params: {'p_appointment_id': id, 'p_call_type': type},
      );
      if (raw is Map<String, dynamic>) return raw;
      if (raw is Map) return Map<String, dynamic>.from(raw);
      if (raw is String) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      }
      return {'allowed': false, 'reason': 'Unexpected backend response'};
    } catch (e) {
      return {
        'allowed': false,
        'reason': e is Exception ? e.toString() : 'Could not start call',
      };
    }
  }

  /// Ends a call session (sets `call_sessions.status = 'ended'`).
  static Future<void> endCallSession({required String sessionId}) async {
    final id = sessionId.trim();
    if (id.isEmpty) return;

    try {
      await _client.rpc(
        'end_call_session',
        params: {'p_session_id': id},
      );
    } catch (_) {
      // Best-effort; call UI can still pop even if backend fails.
    }
  }
}

