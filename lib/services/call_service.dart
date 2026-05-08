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
      final baseChannelName = 'call_${const Uuid().v4().replaceAll('-', '_')}';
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
}
