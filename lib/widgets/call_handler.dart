import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/call_service.dart';
import '../screens/call_screen.dart';

class CallHandler extends StatefulWidget {
  final Widget child;
  const CallHandler({super.key, required this.child});

  @override
  State<CallHandler> createState() => _CallHandlerState();
}

class _CallHandlerState extends State<CallHandler> {
  final CallService _callService = CallService();
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _setupCallListener();
  }

  void _setupCallListener() {
    final myUserId = _supabase.auth.currentUser?.id;
    if (myUserId != null) {
      _callService.listenForIncomingCalls(myUserId, (callData) {
        if (mounted) {
          _showIncomingCallDialog(callData);
        }
      });
    }
  }

  void _showIncomingCallDialog(Map<String, dynamic> callData) {
    // Navigate to call screen automatically for incoming calls
    // In a real app, you might show a notification or a dialog first.
    // Here we navigate directly to the CallScreen which has Accept/Decline buttons.
    final channelName = callData['channel_name']?.toString() ?? '';
    final isAudio = channelName.endsWith('_audio');

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CallScreen(
          callId: callData['id'].toString(),
          channelName: channelName,
          isCaller: false,
          remoteUserId: 'Patient', // You could fetch the caller name here
          isAudioOnly: isAudio,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _callService.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
