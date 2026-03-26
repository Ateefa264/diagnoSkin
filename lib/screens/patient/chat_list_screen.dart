import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/patient_data_service.dart';
import '../../services/call_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<Map<String, dynamic>> _chats = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _formatThreadTime(dynamic raw) {
    if (raw == null) return '';
    final parsed = DateTime.tryParse(raw.toString());
    if (parsed == null) return '';
    final dt = parsed.toUtc().add(const Duration(hours: 5));
    final now = DateTime.now();
    final nowPkt = now.toUtc().add(const Duration(hours: 5));
    final isToday =
        dt.year == nowPkt.year && dt.month == nowPkt.month && dt.day == nowPkt.day;
    return isToday ? DateFormat('h:mm a').format(dt) : DateFormat('EEE').format(dt);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final chats = await PatientDataService.fetchChatThreads();
      if (!mounted) return;
      setState(() => _chats = chats);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    double wp(double percent) => width * percent / 100;
    double hp(double percent) => height * percent / 100;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Messages',
          style: TextStyle(fontSize: wp(4.5), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      backgroundColor: const Color(0xFFF8F9FB),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Text(_error!, style: const TextStyle(color: Colors.red)),
                )
              : _chats.isEmpty
                  ? const Center(child: Text('No chats yet.'))
                  : ListView.builder(
                      padding: EdgeInsets.all(wp(4)),
                      itemCount: _chats.length,
                      itemBuilder: (context, index) {
                        final chat = _chats[index];
                        return Card(
                          margin: EdgeInsets.only(bottom: hp(1.5)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(wp(3)),
                          ),
                          child: ListTile(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatDetailScreen(
                                    threadId: (chat['id'] ?? '').toString(),
                                    title: (chat['doctor_name'] ?? 'Doctor').toString(),
                                  ),
                                ),
                              );
                              await _load();
                            },
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey.shade200,
                              child: const Icon(Icons.person_rounded, color: Colors.grey),
                            ),
                            title: Text(
                              (chat['doctor_name'] ?? 'Doctor').toString(),
                              style: TextStyle(fontSize: wp(4), fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              (chat['last_message'] ?? '').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: wp(3.5)),
                            ),
                            trailing: Text(
                              _formatThreadTime(
                                chat['last_message_at'] ?? chat['updated_at'],
                              ),
                              style: TextStyle(fontSize: wp(3)),
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}

class ChatDetailScreen extends StatefulWidget {
  final String threadId;
  final String title;
  const ChatDetailScreen({
    super.key,
    required this.threadId,
    required this.title,
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _loading = true;

  String _formatMessageTime(dynamic raw) {
    if (raw == null) return '';
    final parsed = DateTime.tryParse(raw.toString());
    if (parsed == null) return '';
    final dt = parsed.toUtc().add(const Duration(hours: 5));
    return DateFormat('EEE, d MMM • h:mm a').format(dt);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rows = await PatientDataService.fetchChatMessages(widget.threadId);
    if (!mounted) return;
    setState(() {
      _messages = rows;
      _loading = false;
    });
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await PatientDataService.sendPatientMessage(
      threadId: widget.threadId,
      message: text,
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        leading: BackButton(color: Colors.black),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.grey.shade200,
              child: Icon(Icons.person_rounded, color: Colors.grey),
            ),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const Text(
                  "Online",
                  style: TextStyle(fontSize: 12, color: Colors.green),
                ),
              ],
            ),
          ],
        ),
      ),
      backgroundColor: const Color(0xFFF8F9FB),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(10),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isMe = (msg['sender_role'] ?? '') == 'patient';
                      return Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isMe ? Colors.blue.shade700 : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                (msg['message'] ?? '').toString(),
                                style: TextStyle(
                                  color: isMe ? Colors.white : Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatMessageTime(msg['created_at']),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isMe ? Colors.white70 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: "Type a message...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.send, color: Colors.blue),
            onPressed: _send,
          ),
        ],
      ),
    );
  }
}

class CallScreen extends StatelessWidget {
  final String counterpartyName;
  final String sessionId;
  const CallScreen({
    super.key,
    required this.counterpartyName,
    required this.sessionId,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    double wp(double percent) => width * percent / 100;
    double hp(double percent) => height * percent / 100;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: wp(15),
              backgroundColor: Colors.grey.shade200,
              child: Icon(
                Icons.person_rounded,
                size: wp(15),
                color: Colors.grey,
              ),
            ),
            SizedBox(height: hp(2)),
            Text(
              'Calling $counterpartyName...',
              style: TextStyle(color: Colors.white, fontSize: wp(4)),
            ),
            SizedBox(height: hp(2)),
            ElevatedButton(
              onPressed: () async {
                await CallService.endCallSession(sessionId: sessionId);
                if (!context.mounted) return;
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: const CircleBorder(),
                padding: EdgeInsets.all(wp(4)),
              ),
              child: Icon(
                Icons.call_end_rounded,
                color: Colors.white,
                size: wp(5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
