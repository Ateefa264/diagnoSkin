import 'package:flutter/material.dart';
import '../../utils/responsive.dart';

class DoctorScheduleManagementScreen extends StatefulWidget {
  const DoctorScheduleManagementScreen({super.key});

  @override
  State<DoctorScheduleManagementScreen> createState() =>
      _DoctorScheduleManagementScreenState();
}

class _DoctorScheduleManagementScreenState
    extends State<DoctorScheduleManagementScreen> {
  // Mock schedule data - replace with actual data from backend
  final List<Map<String, dynamic>> _scheduleSlots = [
    {
      'day': 'Monday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': false},
        {'time': '03:00 PM - 04:00 PM', 'available': true},
      ],
    },
    {
      'day': 'Tuesday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': true},
      ],
    },
    {
      'day': 'Wednesday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': false},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
        {'time': '02:00 PM - 03:00 PM', 'available': true},
      ],
    },
    {
      'day': 'Thursday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': true},
      ],
    },
    {
      'day': 'Friday',
      'slots': [
        {'time': '09:00 AM - 10:00 AM', 'available': true},
        {'time': '10:00 AM - 11:00 AM', 'available': false},
        {'time': '02:00 PM - 03:00 PM', 'available': true},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Manage Schedule',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: rh(8)),
            Container(
              padding: EdgeInsets.all(rw(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFE0E7FF),
                borderRadius: BorderRadius.circular(rs(12)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: rs(20),
                    color: const Color(0xFF4F46E5),
                  ),
                  SizedBox(width: rw(12)),
                  Expanded(
                    child: Text(
                      'Toggle time slots to make them available or unavailable for appointments.',
                      style: TextStyle(
                        fontSize: rs(13),
                        color: const Color(0xFF4C1D95),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: rh(24)),
            ..._scheduleSlots.map((daySchedule) {
              return _buildDayScheduleCard(
                context,
                responsive,
                day: daySchedule['day'] as String,
                slots: daySchedule['slots'] as List<Map<String, dynamic>>,
              );
            }).toList(),
            SizedBox(height: rh(20)),
          ],
        ),
      ),
    );
  }

  Widget _buildDayScheduleCard(
    BuildContext context,
    Responsive responsive, {
    required String day,
    required List<Map<String, dynamic>> slots,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Card(
      margin: EdgeInsets.only(bottom: rh(12)),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              day,
              style: TextStyle(
                fontSize: rs(18),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C3E50),
              ),
            ),
            SizedBox(height: rh(12)),
            ...slots.map((slot) {
              return Padding(
                padding: EdgeInsets.only(bottom: rh(8)),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: rw(12),
                          vertical: rh(10),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FB),
                          borderRadius: BorderRadius.circular(rs(8)),
                        ),
                        child: Text(
                          slot['time'] as String,
                          style: TextStyle(
                            fontSize: rs(14),
                            color: const Color(0xFF4A5568),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: rw(12)),
                    Switch(
                      value: slot['available'] as bool,
                      onChanged: (value) {
                        setState(() {
                          slot['available'] = value;
                        });
                      },
                      activeColor: const Color(0xFF059669),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
