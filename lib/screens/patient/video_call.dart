import 'package:flutter/material.dart';
import '../../services/call_service.dart';

class VideoCallPage extends StatefulWidget {
  final String counterpartyName;
  final String sessionId;
  const VideoCallPage({
    super.key,
    required this.counterpartyName,
    required this.sessionId,
  });

  @override
  State<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends State<VideoCallPage> {
  bool isMuted = false;
  bool videoOff = false;
  bool frontCamera = true;

  void _toggleMute() => setState(() => isMuted = !isMuted);
  void _toggleVideo() => setState(() => videoOff = !videoOff);
  void _toggleCamera() => setState(() => frontCamera = !frontCamera);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Fullscreen Doctor Video
          Positioned.fill(
            child: Container(
              color: Colors.black,
              child: const Center(
                child: Icon(Icons.videocam, color: Colors.white30, size: 80),
              ),
            ),
          ),

          // Top Bar
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: _circleButton(Icons.arrow_back),
                ),
                Text(
                  "Calling ${widget.counterpartyName}",
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
                GestureDetector(
                  onTap: () {},
                  child: _circleButton(Icons.more_vert),
                ),
              ],
            ),
          ),

          // Doctor Info Card
          Positioned(
            top: 110,
            left: 16,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 22,
                    backgroundImage: AssetImage("assets/doctor1.png"),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.counterpartyName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const Text(
                        "Dermatologist",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.circle, color: Colors.green, size: 12),
                ],
              ),
            ),
          ),

          // User Small Camera
          Positioned(
            bottom: 170,
            right: 16,
            child: Container(
              width: 90,
              height: 130,
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.person, color: Colors.white38, size: 40),
              ),
            ),
          ),

          // Bottom Controls
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _controlButton(
                  icon: isMuted ? Icons.mic_off : Icons.mic,
                  active: isMuted,
                  onTap: _toggleMute,
                ),
                const SizedBox(width: 16),
                _controlButton(
                  icon: videoOff ? Icons.videocam_off : Icons.videocam,
                  active: videoOff,
                  onTap: _toggleVideo,
                ),
                const SizedBox(width: 16),
                _endCallButton(),
                const SizedBox(width: 16),
                _controlButton(
                  icon: Icons.flip_camera_android,
                  onTap: _toggleCamera,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(
        color: Colors.white24,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _controlButton({
    required IconData icon,
    required VoidCallback onTap,
    bool active = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: active ? Colors.grey[700] : const Color(0xFFE9EDF4),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: active ? Colors.white : Colors.black87),
      ),
    );
  }

  Widget _endCallButton() {
    return GestureDetector(
      onTap: () async {
        await CallService.endCallSession(sessionId: widget.sessionId);
        if (!mounted) return;
        Navigator.of(context).pop();
      },
      child: Container(
        width: 65,
        height: 65,
        decoration: const BoxDecoration(
          color: Colors.red,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.call_end, color: Colors.white, size: 28),
      ),
    );
  }
}
