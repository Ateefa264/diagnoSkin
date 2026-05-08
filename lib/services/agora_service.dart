import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class AgoraService {
  static final AgoraService _instance = AgoraService._internal();
  factory AgoraService() => _instance;
  AgoraService._internal();

  late RtcEngine engine;
  bool _isInitialized = false;

  Future<void> initialize(String appId) async {
    if (_isInitialized) return;
    
    // Request permissions
    await [Permission.microphone, Permission.camera].request();
    
    engine = createAgoraRtcEngine();
    await engine.initialize(RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));
    
    await engine.enableVideo();
    _isInitialized = true;
  }

  Future<String?> fetchToken(String channelName, int uid) async {
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'generate-agora-token',
        body: {'channelName': channelName, 'uid': uid},
      );
      return response.data['token'] as String?;
    } catch (e) {
      print('Error fetching token: $e');
      return null;
    }
  }

  Future<void> joinChannel(String token, String channelName, int uid, {bool isAudioOnly = false}) async {
    if (!isAudioOnly) {
      await engine.startPreview();
    }
    await engine.joinChannel(
      token: token,
      channelId: channelName,
      uid: uid,
      options: ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: !isAudioOnly,
        publishMicrophoneTrack: true,
      ),
    );
  }

  Future<void> leaveChannel() async {
    await engine.stopPreview();
    await engine.leaveChannel();
  }
  
  Future<void> dispose() async {
    await engine.release();
    _isInitialized = false;
  }
}
