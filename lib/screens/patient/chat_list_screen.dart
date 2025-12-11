import 'package:flutter/material.dart';
import 'video_call.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    double wp(double percent) => width * percent / 100;
    double hp(double percent) => height * percent / 100;

    final List<Map<String, dynamic>> chats = [
      {
        'name': 'Dr. Sarah Johnson',
        'role': 'Dermatologist',
        'lastMessage':
            'The results look normal. Continue with the current treatment...',
        'time': '2 min ago',
        'isOnline': true,
      },
      {
        'name': 'Dr. Michael Chen',
        'role': 'Dermatologist',
        'lastMessage':
            'Thank you for the follow-up images. I\'ll review them soon.',
        'time': '1 hour ago',
        'isOnline': false,
      },
      {
        'name': 'Support Team',
        'role': 'Medical Support',
        'lastMessage': 'Your appointment has been confirmed for tomorrow.',
        'time': '3 hours ago',
        'isOnline': true,
      },
    ];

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
      body: ListView.builder(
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
                      doctorName: chat['name'],
                      isOnline: chat['isOnline'],
                    ),
                  ),
                );
              },
              leading: CircleAvatar(
                backgroundColor: Colors.grey.shade200,
                child: Icon(Icons.person_rounded, color: Colors.grey),
              ),
              title: Text(
                chat['name'],
                style: TextStyle(fontSize: wp(4), fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                chat['lastMessage'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: wp(3.5)),
              ),
              trailing: Text(chat['time'], style: TextStyle(fontSize: wp(3))),
            ),
          );
        },
      ),
    );
  }
}

class ChatDetailScreen extends StatelessWidget {
  final String doctorName;
  final bool isOnline;

  const ChatDetailScreen({
    super.key,
    required this.doctorName,
    required this.isOnline,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    double wp(double percent) => width * percent / 100;
    double hp(double percent) => height * percent / 100;

    final List<Map<String, dynamic>> messages = [
      {
        'isMe': false,
        'text': "Hello! I've reviewed your skin analysis results.",
        'time': "10:30 AM",
      },
      {
        'isMe': true,
        'text': "Hi Dr. Johnson, I'm feeling better.",
        'time': "10:32 AM",
      },
      {
        'isMe': false,
        'text': "Continue with the current treatment plan for another week.",
        'time': "10:35 AM",
      },
      {
        'isMe': true,
        'text': "Thank you! Should I schedule a follow-up?",
        'time': "10:38 AM",
      },
      {
        'isMe': false,
        'text': "Yes, let's schedule a check-up in 2 weeks.",
        'time': "2 min ago",
      },
    ];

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
            SizedBox(width: wp(2)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctorName,
                  style: TextStyle(
                    fontSize: wp(4),
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  isOnline ? "Online" : "Offline",
                  style: TextStyle(fontSize: wp(3), color: Colors.green),
                ),
              ],
            ),
          ],
        ),
        // actions: [
        //   IconButton(
        //     onPressed: () {
        //       Navigator.push(
        //         context,
        //         MaterialPageRoute(
        //           builder: (_) => CallScreen(doctorName: doctorName),
        //         ),
        //       );
        //     },
        //     icon: Icon(Icons.call_rounded, color: Colors.green, size: wp(5.5)),
        //   ),
        //   IconButton(
        //     onPressed: () {
        //       Navigator.push(
        //         context,
        //         MaterialPageRoute(
        //           builder: (_) => VideoCallPage(doctorName: doctorName),
        //         ),
        //       );
        //     },
        //     icon: Icon(
        //       Icons.videocam_rounded,
        //       color: Colors.blue,
        //       size: wp(5.5),
        //     ),
        //   ),
        // ],
      ),
      backgroundColor: const Color(0xFFF8F9FB),
      body: Padding(
        padding: EdgeInsets.all(wp(4)),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return Align(
                    alignment: msg['isMe']
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: hp(0.5)),
                      padding: EdgeInsets.all(wp(3)),
                      decoration: BoxDecoration(
                        color: msg['isMe']
                            ? Colors.blue.shade700
                            : Colors.white,
                        borderRadius: BorderRadius.circular(wp(2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg['text'],
                            style: TextStyle(
                              color: msg['isMe'] ? Colors.white : Colors.black,
                              fontSize: wp(3.5),
                            ),
                          ),
                          SizedBox(height: hp(0.5)),
                          Text(
                            msg['time'],
                            style: TextStyle(
                              fontSize: wp(2.5),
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
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: wp(3),
                        vertical: hp(1),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(wp(2)),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: wp(2)),
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.send_rounded,
                    color: Colors.blue,
                    size: wp(5),
                  ),
                ),
              ],
            ),
          ],
        ),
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
