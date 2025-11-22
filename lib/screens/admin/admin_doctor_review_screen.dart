import 'package:flutter/material.dart';

class AdminDoctorReviewScreen extends StatelessWidget {
  final String doctorId;
  final String doctorName;

  const AdminDoctorReviewScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final shortestSide = screenWidth < screenHeight
        ? screenWidth
        : screenHeight;

    double rw(double value) => screenWidth * (value / 375); // base width
    double rh(double value) => screenHeight * (value / 812); // base height
    double rs(double value) => shortestSide * (value / 375);

    // Mock data - replace with backend data
    final Map<String, dynamic> doctorData = {
      'name': doctorName,
      'email': 'doctor@example.com',
      'phone': '+1 (555) 123-4567',
      'specialization': 'Dermatologist',
      'license': 'DRM-45892-NY',
      'degrees': ['MD, Harvard Medical School', 'Board Certified Dermatology'],
      'clinic': 'New York Dermatology Center',
      'address': '123 Medical Plaza, New York, NY 10001',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Doctor Profile Review',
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
            // Profile Header
            _buildProfileHeader(rw, rh, rs, doctorData),

            SizedBox(height: rh(16)),

            // Contact Information
            _buildSection(
              rw,
              rh,
              rs,
              title: 'Contact Information',
              children: [
                _buildInfoRow(
                  rw,
                  rs,
                  icon: Icons.email_rounded,
                  label: 'Email',
                  value: doctorData['email'],
                ),
                SizedBox(height: rh(12)),
                _buildInfoRow(
                  rw,
                  rs,
                  icon: Icons.phone_rounded,
                  label: 'Phone',
                  value: doctorData['phone'],
                ),
              ],
            ),

            SizedBox(height: rh(16)),

            // Professional Information
            _buildSection(
              rw,
              rh,
              rs,
              title: 'Professional Information',
              children: [
                _buildInfoRow(
                  rw,
                  rs,
                  icon: Icons.badge_rounded,
                  label: 'PMC License',
                  value: doctorData['license'],
                ),
                SizedBox(height: rh(12)),
                _buildInfoRow(
                  rw,
                  rs,
                  icon: Icons.local_hospital_rounded,
                  label: 'Clinic',
                  value: doctorData['clinic'],
                ),
                SizedBox(height: rh(12)),
                _buildInfoRow(
                  rw,
                  rs,
                  icon: Icons.location_on_rounded,
                  label: 'Address',
                  value: doctorData['address'],
                ),
              ],
            ),

            SizedBox(height: rh(16)),

            // Degrees & Certifications
            _buildSection(
              rw,
              rh,
              rs,
              title: 'Degrees & Certifications',
              children: [
                ...doctorData['degrees'].map<Widget>((degree) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: rh(8)),
                    child: Row(
                      children: [
                        Icon(
                          Icons.school_rounded,
                          size: rs(16),
                          color: const Color(0xFF059669),
                        ),
                        SizedBox(width: rw(8)),
                        Expanded(
                          child: Text(
                            degree,
                            style: TextStyle(
                              fontSize: rs(14),
                              color: const Color(0xFF4A5568),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),

            SizedBox(height: rh(16)),

            // Certificates placeholders
            _buildSection(
              rw,
              rh,
              rs,
              title: 'Certificates',
              children: [
                _buildCertificatePlaceholder(rw, rs, 'Medical License'),
                SizedBox(height: rh(8)),
                _buildCertificatePlaceholder(rw, rs, 'Degree Certificate'),
                SizedBox(height: rh(8)),
                _buildCertificatePlaceholder(rw, rs, 'CNIC'),
              ],
            ),

            SizedBox(height: rh(24)),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleApprove(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      padding: EdgeInsets.symmetric(vertical: rh(14)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(rs(8)),
                      ),
                    ),
                    child: Text(
                      'Approve',
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _handleReject(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFEF4444),
                      padding: EdgeInsets.symmetric(vertical: rh(14)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(rs(8)),
                        side: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                    ),
                    child: Text(
                      'Reject',
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(20)),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    double Function(double) rw,
    double Function(double) rh,
    double Function(double) rs,
    Map<String, dynamic> doctorData,
  ) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(20)),
        child: Row(
          children: [
            CircleAvatar(
              radius: rs(40),
              backgroundColor: const Color(0xFFDCFDF7),
              child: Icon(
                Icons.person_rounded,
                size: rs(40),
                color: const Color(0xFF059669),
              ),
            ),
            SizedBox(width: rw(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doctorData['name'],
                    style: TextStyle(
                      fontSize: rs(20),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(height: rh(4)),
                  Text(
                    doctorData['specialization'],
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
      ),
    );
  }

  Widget _buildSection(
    double Function(double) rw,
    double Function(double) rh,
    double Function(double) rs, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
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
              title,
              style: TextStyle(
                fontSize: rs(18),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C3E50),
              ),
            ),
            SizedBox(height: rh(12)),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    double Function(double) rw,
    double Function(double) rs, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: rs(18), color: const Color(0xFF718096)),
        SizedBox(width: rw(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: rs(12),
                  color: const Color(0xFF718096),
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: rs(14),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCertificatePlaceholder(
    double Function(double) rw,
    double Function(double) rs,
    String name,
  ) {
    return Container(
      padding: EdgeInsets.all(rw(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(rs(8)),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.picture_as_pdf_rounded,
            size: rs(20),
            color: const Color(0xFF718096),
          ),
          SizedBox(width: rw(12)),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: rs(14),
                color: const Color(0xFF4A5568),
              ),
            ),
          ),
          Icon(
            Icons.visibility_rounded,
            size: rs(18),
            color: const Color(0xFF3B82F6),
          ),
        ],
      ),
    );
  }

  void _handleApprove(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Doctor'),
        content: const Text('Are you sure you want to approve this doctor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Doctor approved successfully'),
                  backgroundColor: Color(0xFF059669),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _handleReject(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Doctor'),
        content: const Text('Are you sure you want to reject this doctor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Doctor rejected'),
                  backgroundColor: Color(0xFFEF4444),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}
