import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../services/agora_service.dart';
import '../services/call_service.dart';

class CallScreen extends StatefulWidget {
  final String callId;
  final String channelName;
  final bool isCaller;
  final String remoteUserId; 
  final bool isAudioOnly;

  const CallScreen({
    super.key,
    required this.callId,
    required this.channelName,
    required this.isCaller,
    required this.remoteUserId,
    this.isAudioOnly = false,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final CallService _callService = CallService();
  final AgoraService _agoraService = AgoraService();
  
  int? _remoteUid;
  bool _localUserJoined = false;
  bool _isCallAccepted = false;
  String? _token;
  bool _isTimeout = false;
  bool _isMuted = false;
  bool _isVideoOff = false;
  late final RtcEngineEventHandler _agoraEventHandler;

  @override
  void initState() {
    super.initState();
    if (widget.isAudioOnly) {
      _isVideoOff = true;
    }
    _initAgora();
  }

  Future<void> _initAgora() async {
    // You should provide your App ID here or read it from environment
    const appId = String.fromEnvironment('AGORA_APP_ID', defaultValue: 'YOUR_AGORA_APP_ID_HERE');
    if (appId == 'YOUR_AGORA_APP_ID_HERE') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Agora App ID not configured. Please provide it via --dart-define=AGORA_APP_ID=your_id')),
        );
      }
      return;
    }
    await _agoraService.initialize(appId);

    if (widget.isAudioOnly) {
      await _agoraService.engine.disableVideo();
    } else {
      await _agoraService.engine.enableVideo();
    }

    _agoraEventHandler = RtcEngineEventHandler(
      onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
        debugPrint("local user ${connection.localUid} joined");
        if (mounted) {
          setState(() {
            _localUserJoined = true;
          });
        }
      },
      onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
        debugPrint("remote user $remoteUid joined");
        if (mounted) {
          setState(() {
            _remoteUid = remoteUid;
          });
        }
        if (widget.isCaller) {
          _callService.updateCallStatus(widget.callId, 'accepted');
        }
      },
      onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
        debugPrint("remote user $remoteUid left channel");
        if (mounted) {
          setState(() {
            _remoteUid = null;
          });
        }
        _endCall();
      },
    );

    _agoraService.engine.registerEventHandler(_agoraEventHandler);

    _token = await _agoraService.fetchToken(widget.channelName, 0);

    if (widget.isCaller) {
      await _joinChannel();
      
      // Auto timeout after 30 seconds if nobody joined
      Future.delayed(const Duration(seconds: 30), () {
        if (_remoteUid == null && mounted) {
          setState(() => _isTimeout = true);
          _endCall();
        }
      });
    }
  }

  Future<void> _joinChannel() async {
    if (_token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to fetch Agora token')),
      );
      return;
    }
    await _agoraService.joinChannel(_token!, widget.channelName, 0, isAudioOnly: widget.isAudioOnly);
  }

  void _endCall() async {
    // Don't await the DB update to keep the UI responsive
    _callService.updateCallStatus(widget.callId, 'ended').catchError((e) {
      debugPrint("Error updating call status on end: $e");
    });
    
    await _agoraService.leaveChannel();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _acceptCall() async {
    setState(() {
      _isCallAccepted = true;
    });
    await _callService.updateCallStatus(widget.callId, 'accepted');
    await _joinChannel();
  }

  void _declineCall() async {
    await _callService.updateCallStatus(widget.callId, 'rejected');
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _onToggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _agoraService.engine.muteLocalAudioStream(_isMuted);
  }

  void _onToggleVideo() {
    setState(() {
      _isVideoOff = !_isVideoOff;
    });
    _agoraService.engine.muteLocalVideoStream(_isVideoOff);
  }

  void _onSwitchCamera() {
    _agoraService.engine.switchCamera();
  }

  @override
  void dispose() {
    _agoraService.engine.unregisterEventHandler(_agoraEventHandler);
    _agoraService.leaveChannel(); // Leave just in case
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isCaller && !_isCallAccepted) {
      return Scaffold(
        backgroundColor: Colors.black87,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
              const SizedBox(height: 20),
              Text(
                'Incoming call from ${widget.remoteUserId}...',
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
              const SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton(
                    heroTag: 'decline_btn',
                    backgroundColor: Colors.red,
                    onPressed: _declineCall,
                    child: const Icon(Icons.call_end, color: Colors.white),
                  ),
                  FloatingActionButton(
                    heroTag: 'accept_btn',
                    backgroundColor: Colors.green,
                    onPressed: _acceptCall,
                    child: const Icon(Icons.call, color: Colors.white),
                  ),
                ],
              )
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: _remoteVideo(),
          ),
          if (!widget.isAudioOnly)
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    width: 120,
                    height: 160,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white38, width: 1),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _localUserJoined && !_isVideoOff
                          ? AgoraVideoView(
                              controller: VideoViewController(
                                rtcEngine: _agoraService.engine,
                                canvas: const VideoCanvas(uid: 0),
                              ),
                            )
                          : const Center(
                              child: Icon(Icons.person, color: Colors.white, size: 40),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FloatingActionButton(
                    heroTag: 'mute_btn',
                    mini: true,
                    backgroundColor: _isMuted ? Colors.redAccent : Colors.white24,
                    onPressed: _onToggleMute,
                    child: Icon(
                      _isMuted ? Icons.mic_off : Icons.mic,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 15),
                  if (!widget.isAudioOnly) ...[
                    FloatingActionButton(
                      heroTag: 'video_btn',
                      mini: true,
                      backgroundColor: _isVideoOff ? Colors.redAccent : Colors.white24,
                      onPressed: _onToggleVideo,
                      child: Icon(
                        _isVideoOff ? Icons.videocam_off : Icons.videocam,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 15),
                  ],
                  FloatingActionButton(
                    heroTag: 'end_call_btn',
                    backgroundColor: Colors.red,
                    onPressed: _endCall,
                    child: const Icon(Icons.call_end, color: Colors.white, size: 30),
                  ),
                  const SizedBox(width: 15),
                  FloatingActionButton(
                    heroTag: 'switch_camera_btn',
                    mini: true,
                    backgroundColor: Colors.white24,
                    onPressed: _onSwitchCamera,
                    child: const Icon(Icons.switch_camera, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _remoteVideo() {
    if (_remoteUid != null) {
      if (widget.isAudioOnly || _isVideoOff) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: Color(0xFFE6E9F4),
              child: Icon(Icons.person, size: 60, color: Color(0xFF4A56E2)),
            ),
            const SizedBox(height: 24),
            Text(
              widget.remoteUserId,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Ongoing Audio Call',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        );
      }
      return AgoraVideoView(
        controller: VideoViewController.remote(
          rtcEngine: _agoraService.engine,
          canvas: VideoCanvas(uid: _remoteUid),
          connection: RtcConnection(channelId: widget.channelName),
        ),
      );
    } else {
      return Text(
        _isTimeout ? 'Call Timed Out' : 'Waiting for remote user to join...',
        style: const TextStyle(color: Colors.white, fontSize: 16),
        textAlign: TextAlign.center,
      );
    }
  }
}
