import 'package:flutter/material.dart';
import 'video_call.dart';
import 'package:diagnoskin/data/chat_data.dart';
import '../../services/patient_data_service.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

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
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: PatientDataService.fetchChats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }
          final chats = snapshot.data ?? [];
          if (chats.isEmpty) {
            return const Center(child: Text('No chats yet.'));
          }
          return ListView.builder(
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
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatDetailScreen(
                      chatIndex: index, // pass the index of the chat
                    ),
                  ),
                );
              },

              leading: CircleAvatar(
                backgroundColor: Colors.grey.shade200,
                child: Icon(Icons.person_rounded, color: Colors.grey),
              ),
              title: Text(
                (chat['name'] ?? chat['doctor_name'] ?? 'Chat').toString(),
                style: TextStyle(fontSize: wp(4), fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                (chat['lastMessage'] ?? chat['last_message'] ?? '').toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: wp(3.5)),
              ),
              trailing: Text(
                (chat['time'] ?? '').toString(),
                style: TextStyle(fontSize: wp(3)),
              ),
            ),
          );
            },
          );
        },
      ),
    );
  }
}

class ChatDetailScreen extends StatefulWidget {
  final int chatIndex; // index of the chat in chatList

  const ChatDetailScreen({super.key, required this.chatIndex});

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final chat = chatList[widget.chatIndex];
    final messages = chat['messages'] as List;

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
                  chat['name'],
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                Text(
                  chat['isOnline'] ? "Online" : "Offline",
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
            child: ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                return Align(
                  alignment: msg['isMe']
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 5),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: msg['isMe'] ? Colors.blue.shade700 : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['text'],
                          style: TextStyle(
                            color: msg['isMe'] ? Colors.white : Colors.black,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          msg['time'],
                          style: TextStyle(
                            fontSize: 12,
                            color: msg['isMe'] ? Colors.white70 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          _buildMessageInput(messages),
        ],
      ),
    );
  }

  Widget _buildMessageInput(List messages) {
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
            onPressed: () {
              if (_controller.text.trim().isEmpty) return;

              final now = TimeOfDay.now().format(context);
              setState(() {
                messages.add({
                  'isMe': true,
                  'text': _controller.text.trim(),
                  'time': '11:02',
                });
              });

              _controller.clear();
            },
          ),
        ],
      ),
    );
  }
}

class CallScreen extends StatelessWidget {
  final String doctorName;
  const CallScreen({super.key, required this.doctorName});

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
              'Calling $doctorName...',
              style: TextStyle(color: Colors.white, fontSize: wp(4)),
            ),
            SizedBox(height: hp(2)),
            ElevatedButton(
              onPressed: () {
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
