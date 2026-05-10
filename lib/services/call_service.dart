import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class CallService {
  final SupabaseClient _supabase = Supabase.instance.client;
  RealtimeChannel? _callSubscription;

  /// Listen for incoming calls for a specific user
  void listenForIncomingCalls(String myUserId, Function(Map<String, dynamic>) onCallReceived) {
    _callSubscription = _supabase
        .channel('public:calls')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'calls',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'receiver_id',
            value: myUserId,
          ),
          callback: (payload) {
            final newCall = payload.newRecord;
            if (newCall['status'] == 'ringing') {
              onCallReceived(newCall);
            }
          },
        )
        .subscribe();
  }

  /// Stop listening (e.g., on logout)
  void stopListening() {
    _callSubscription?.unsubscribe();
  }

  /// Create a new call
  Future<Map<String, dynamic>?> createCall({
    required String callerId,
    required String receiverId,
    bool isAudioOnly = false,
  }) async {
    try {
      final baseChannelName =
          'call_${Uuid().v4().replaceAll('-', '_')}';
      final channelName = isAudioOnly ? '${baseChannelName}_audio' : baseChannelName;
      
      final response = await _supabase.from('calls').insert({
        'caller_id': callerId,
        'receiver_id': receiverId,
        'channel_name': channelName,
        'status': 'ringing',
      }).select().single();
      
      return response;
    } catch (e) {
      print('Error creating call: $e');
      return null;
    }
  }

  /// Update call status (ringing / accepted / ended / rejected)
  Future<void> updateCallStatus(String callId, String status) async {
    try {
      await _supabase.from('calls').update({'status': status}).eq('id', callId);
    } catch (e) {
      print('Error updating call status: $e');
    }
  }

  /// Listen to a specific call's status changes (e.g. when waiting for receiver to accept)
  Stream<List<Map<String, dynamic>>> listenToCallStatus(String callId) {
    return _supabase
        .from('calls')
        .stream(primaryKey: ['id'])
        .eq('id', callId);
  }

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
      final raw = await Supabase.instance.client.rpc(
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
      await Supabase.instance.client.rpc(
        'end_call_session',
        params: {'p_session_id': id},
      );
    } catch (_) {
      // Best-effort; call UI can still pop even if backend fails.
    }
  }
}
