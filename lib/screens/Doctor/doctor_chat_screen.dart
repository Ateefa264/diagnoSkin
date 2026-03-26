import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/doctor_data_service.dart';

class DoctorChatScreen extends StatefulWidget {
  const DoctorChatScreen({super.key});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  List<Map<String, dynamic>> chats = [];
  bool _loading = true;
  String? _error;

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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await DoctorDataService.fetchChatThreads();
      if (!mounted) return;
      setState(() => chats = data);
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
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : chats.isEmpty
                  ? const Center(child: Text('No conversations yet.'))
                  : ListView.builder(
                      padding: EdgeInsets.all(wp(4)),
                      itemCount: chats.length,
                      itemBuilder: (context, index) {
                        final chat = chats[index];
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
                                  builder: (_) => DoctorChatDetailScreen(
                                    threadId: (chat['id'] ?? '').toString(),
                                    title: (chat['patient_name'] ?? 'Patient').toString(),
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
                              (chat['patient_name'] ?? 'Patient').toString(),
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

class DoctorChatDetailScreen extends StatefulWidget {
  final String threadId;
  final String title;
  const DoctorChatDetailScreen({
    super.key,
    required this.threadId,
    required this.title,
  });

  @override
  State<DoctorChatDetailScreen> createState() => _DoctorChatDetailScreenState();
}

class _DoctorChatDetailScreenState extends State<DoctorChatDetailScreen> {
  final _controller = TextEditingController();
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
    final rows = await DoctorDataService.fetchChatMessages(widget.threadId);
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
    await DoctorDataService.sendDoctorMessage(threadId: widget.threadId, message: text);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final m = _messages[i];
                      final isDoctor = (m['sender_role'] ?? '') == 'doctor';
                      return Align(
                        alignment: isDoctor ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isDoctor ? const Color(0xFFDCFDF7) : const Color(0xFFE6E9F4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text((m['message'] ?? '').toString()),
                              const SizedBox(height: 4),
                              Text(
                                _formatMessageTime(m['created_at']),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDoctor ? Colors.black54 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(hintText: 'Type a message'),
                  ),
                ),
                IconButton(onPressed: _send, icon: const Icon(Icons.send_rounded)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
