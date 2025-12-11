import 'package:flutter/material.dart';

class DoctorScheduleManagementScreen extends StatefulWidget {
  const DoctorScheduleManagementScreen({super.key});

  @override
  State<DoctorScheduleManagementScreen> createState() =>
      _DoctorScheduleManagementScreenState();
}

class _DoctorScheduleManagementScreenState
    extends State<DoctorScheduleManagementScreen> {
  // Mock schedule data
  final List<Map<String, dynamic>> _scheduleSlots = [
    {
      'day': 'Monday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
        {'time': '11:00 AM - 12:00 AM', 'available': false},
        {'time': '12:00 AM - 1:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': false},
        {'time': '03:00 PM - 04:00 PM', 'available': true},
      ],
    },
    {
      'day': 'Tuesday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
        {'time': '11:00 AM - 12:00 AM', 'available': true},
        {'time': '12:00 AM - 1:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': false},
        {'time': '03:00 PM - 04:00 PM', 'available': true},
      ],
    },
    {
      'day': 'Wednesday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': false},
        {'time': '11:00 AM - 12:00 AM', 'available': true},
        {'time': '12:00 AM - 1:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': false},
        {'time': '03:00 PM - 04:00 PM', 'available': true},
      ],
    },
    {
      'day': 'Thursday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
        {'time': '11:00 AM - 12:00 AM', 'available': false},
        {'time': '12:00 AM - 1:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': true},
        {'time': '03:00 PM - 04:00 PM', 'available': true},
      ],
    },
    {
      'day': 'Friday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': false},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
        {'time': '11:00 AM - 12:00 AM', 'available': false},
        {'time': '12:00 AM - 1:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': false},
        {'time': '03:00 PM - 04:00 PM', 'available': true},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Manage Schedule",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoCard(),
              const SizedBox(height: 20),

              ..._scheduleSlots.map((daySchedule) {
                return _dayCard(daySchedule['day'], daySchedule['slots']);
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ℹ Info Card
  Widget _infoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E7FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: const [
          Icon(Icons.info_outline_rounded, size: 26, color: Color(0xFF4F46E5)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Toggle time slots to make them available or unavailable.",
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF312E81),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 📅 Day Card
  Widget _dayCard(String day, List<Map<String, dynamic>> slots) {
    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              day,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),

            const SizedBox(height: 12),

            ...slots.map((slot) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          slot['time'],
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Switch(
                      value: slot['available'],
                      activeColor: const Color(0xFF059669),
                      onChanged: (val) {
                        setState(() {
                          slot['available'] = val;
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
