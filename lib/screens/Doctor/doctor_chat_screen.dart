import 'package:flutter/material.dart';
import '../patient/chat_list_screen.dart';
import '../patient/video_call.dart';
import 'doctor_home_screen.dart';
import 'doctor_schedule_management_screen.dart';
import 'doctor_notification_screen.dart';

class DoctorChatScreen extends StatefulWidget {
  const DoctorChatScreen({super.key});

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  int _currentIndex = 2; // Chat

  final List<Map<String, dynamic>> chats = [
    {
      'name': 'John Doe',
      'role': 'Patient',
      'lastMessage': 'I uploaded the images, please check.',
      'time': '2 min ago',
      'isOnline': true,
    },
    {
      'name': 'Emily Clark',
      'role': 'Patient',
      'lastMessage': 'Can I get a prescription refill?',
      'time': '1 hour ago',
      'isOnline': false,
    },
    {
      'name': 'Admin Support',
      'role': 'Support',
      'lastMessage': 'New booking has been made.',
      'time': '3 hours ago',
      'isOnline': true,
    },
  ];

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    Widget dest = const DoctorHomeScreen();
    switch (index) {
      case 0:
        dest = const DoctorHomeScreen();
        break;
      case 1:
        dest = const DoctorScheduleManagementScreen();
        break;
      case 2:
        dest = const DoctorChatScreen();
        break;
      case 3:
        dest = const DoctorNotificationsScreen();
        break;
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => dest));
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF059669),
        unselectedItemColor: const Color(0xFF718096),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_rounded),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_rounded),
            label: 'Notifications',
          ),
        ],
      ),
    );
  }
}
