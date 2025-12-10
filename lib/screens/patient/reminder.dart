import 'package:flutter/material.dart';
import 'add_reminder_screen.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  int selectedIndex = 4; // Default to Journal-like tab

  void onNavTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
    // TODO: add navigation when routes are ready
  }

  final List<Map<String, String>> reminders = [
    {
      'title': 'Morning Medicine',
      'time': '08:00 AM',
      'date': '12 Oct 2025',
      'desc': 'Take vitamin D and calcium tablets after breakfast.',
    },
    {
      'title': 'Dermatologist Appointment',
      'time': '03:30 PM',
      'date': '14 Oct 2025',
      'desc': 'Clinic visit for eczema follow-up.',
    },
    {
      'title': 'Hydration Reminder',
      'time': 'Every 2 hours',
      'date': 'Daily',
      'desc': 'Drink a glass of water.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    // screen size variables
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    final double basePadding = w * 0.04; // responsive base spacing
    final double fontScale = w / 480; // scale fonts around 390px width

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.8,
        title: Text(
          'Reminders',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20 * fontScale,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(basePadding),
        child: ListView.builder(
          itemCount: reminders.length,
          itemBuilder: (context, index) {
            final r = reminders[index];
            return Container(
              margin: EdgeInsets.only(bottom: basePadding * 0.9),
              padding: EdgeInsets.all(basePadding * 0.9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(w * 0.04),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.09),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: w * 0.055,
                    backgroundColor: index == 2
                        ? const Color(0xFFB2DFDB)
                        : const Color(0xFFE1F5FE),
                    child: Icon(
                      index == 1 ? Icons.event_note : Icons.alarm,
                      color: index == 2 ? Colors.teal[800] : Colors.blue[800],
                      size: w * 0.05,
                    ),
                  ),
                  SizedBox(width: w * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r['title'] ?? '',
                          style: TextStyle(
                            fontSize: 16 * fontScale,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: h * 0.005),
                        Text(
                          "${r['date']} • ${r['time']}",
                          style: TextStyle(
                            fontSize: 13 * fontScale,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: h * 0.008),
                        Text(
                          r['desc'] ?? '',
                          style: TextStyle(
                            fontSize: 14 * fontScale,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: w * 0.02),
                  IconButton(
                    onPressed: () {
                      // TODO: edit reminder
                    },
                    icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                    iconSize: w * 0.06,
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: h * 0.015),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final result = await Navigator.of(context)
                .push<Map<String, String>>(
                  MaterialPageRoute(builder: (_) => const AddReminderPage()),
                );
            if (result != null) {
              setState(() {
                reminders.insert(0, result);
              });
            }
          },
          icon: Icon(Icons.add, size: w * 0.06),
          label: Text(
            'Add Reminder',
            style: TextStyle(fontSize: 15 * fontScale),
          ),
          backgroundColor: const Color(0xFF4A56E2),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: onNavTapped,
        selectedItemColor: const Color(0xFF4A56E2),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        iconSize: w * 0.065,
        selectedFontSize: 13 * fontScale,
        unselectedFontSize: 12 * fontScale,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner_outlined),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_hospital_outlined),
            label: 'Doctors',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            label: 'Journal',
          ),
        ],
      ),
    );
  }
}
