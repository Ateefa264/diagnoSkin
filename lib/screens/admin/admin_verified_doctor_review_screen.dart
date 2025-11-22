import 'package:flutter/material.dart';
import '../../utils/responsive.dart';
import 'admin_doctor_review_screen.dart';

class AdminVerifiedDoctorsScreen extends StatelessWidget {
  const AdminVerifiedDoctorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // MediaQuery responsive helpers
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final shortestSide = screenWidth < screenHeight
        ? screenWidth
        : screenHeight;

    double rw(double value) => screenWidth * (value / 375);
    double rh(double value) => screenHeight * (value / 812);
    double rs(double value) => shortestSide * (value / 375);

    // Mock data - replace with backend API data
    final List<Map<String, dynamic>> verifiedDoctors = [
      {
        'name': 'Dr. Sarah Johnson',
        'specialization': 'Dermatologist',
        'license': 'DRM-45892-NY',
        'phone': '+1 (555) 123-4567',
        'id': '1',
      },
      {
        'name': 'Dr. Michael Chen',
        'specialization': 'Cosmetic Dermatology',
        'license': 'DRM-45893-CA',
        'phone': '+1 (555) 234-5678',
        'id': '2',
      },
      {
        'name': 'Dr. Emily Rodriguez',
        'specialization': 'Pediatric Dermatology',
        'license': 'DRM-45894-TX',
        'phone': '+1 (555) 345-6789',
        'id': '3',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Verified Doctors',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      body: verifiedDoctors.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: rs(64),
                    color: const Color(0xFF718096),
                  ),
                  SizedBox(height: rh(16)),
                  Text(
                    'No verified doctors',
                    style: TextStyle(
                      fontSize: rs(18),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(rw(16)),
              itemCount: verifiedDoctors.length,
              itemBuilder: (context, index) {
                final doctor = verifiedDoctors[index];
                return _buildDoctorCard(rw, rh, rs, doctor, context);
              },
            ),
    );
  }

  Widget _buildDoctorCard(
    double Function(double) rw,
    double Function(double) rh,
    double Function(double) rs,
    Map<String, dynamic> doctor,
    BuildContext context,
  ) {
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
            Row(
              children: [
                CircleAvatar(
                  radius: rs(24),
                  backgroundColor: const Color(0xFFE6E9F4),
                  child: Icon(
                    Icons.person_rounded,
                    color: const Color(0xFF4A5568),
                    size: rs(24),
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor['name'],
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: rh(4)),
                      Text(
                        doctor['specialization'],
                        style: TextStyle(
                          fontSize: rs(14),
                          color: const Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(16)),
            Divider(height: 1, color: const Color(0xFFE2E8F0)),
            SizedBox(height: rh(12)),
            Row(
              children: [
                Icon(
                  Icons.badge_rounded,
                  size: rs(16),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(8)),
                Expanded(
                  child: Text(
                    'License: ${doctor['license']}',
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(8)),
            Row(
              children: [
                Icon(
                  Icons.phone_rounded,
                  size: rs(16),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(8)),
                Expanded(
                  child: Text(
                    doctor['phone'],
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(16)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminDoctorReviewScreen(
                        doctorId: doctor['id'],
                        doctorName: doctor['name'],
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  padding: EdgeInsets.symmetric(vertical: rh(12)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(rs(8)),
                  ),
                ),
                child: Text(
                  'View Details',
                  style: TextStyle(
                    fontSize: rs(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
