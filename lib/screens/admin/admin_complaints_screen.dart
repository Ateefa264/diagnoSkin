import 'package:flutter/material.dart';
import 'admin_complaint_detail_screen.dart';

class AdminComplaintsScreen extends StatelessWidget {
  const AdminComplaintsScreen({super.key});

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
    final List<Map<String, dynamic>> complaints = [
      {
        'id': '1',
        'userName': 'John Doe',
        'doctorName': 'Dr. Sarah Johnson',
        'summary': 'Wrong diagnosis provided',
        'status': 'Pending',
        'date': '2024-01-15',
      },
      {
        'id': '2',
        'userName': 'Jane Smith',
        'doctorName': null,
        'summary': 'App issue - unable to upload photos',
        'status': 'Pending',
        'date': '2024-01-14',
      },
      {
        'id': '3',
        'userName': 'Mike Wilson',
        'doctorName': 'Dr. Michael Chen',
        'summary': 'Payment issue - charged twice',
        'status': 'Resolved',
        'date': '2024-01-13',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Complaints Management',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      body: complaints.isEmpty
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
                    'No complaints',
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
              itemCount: complaints.length,
              itemBuilder: (context, index) {
                final complaint = complaints[index];
                return _buildComplaintCard(
                  context,
                  complaint: complaint,
                  rw: rw,
                  rh: rh,
                  rs: rs,
                  onViewDetails: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminComplaintDetailScreen(
                          complaintId: complaint['id'],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildComplaintCard(
    BuildContext context, {
    required Map<String, dynamic> complaint,
    required double Function(double) rw,
    required double Function(double) rh,
    required double Function(double) rs,
    required VoidCallback onViewDetails,
  }) {
    final isResolved = complaint['status'] == 'Resolved';
    final statusColor = isResolved
        ? const Color(0xFF059669)
        : const Color(0xFFD97706);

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
            // Header row with icon, user, and status
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(rw(8)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(rs(8)),
                  ),
                  child: Icon(
                    Icons.report_problem_rounded,
                    size: rs(20),
                    color: const Color(0xFFEF4444),
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        complaint['userName'],
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      if (complaint['doctorName'] != null) ...[
                        SizedBox(height: rh(4)),
                        Text(
                          'Against: ${complaint['doctorName']}',
                          style: TextStyle(
                            fontSize: rs(13),
                            color: const Color(0xFF718096),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: rw(10),
                    vertical: rh(4),
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(rs(12)),
                  ),
                  child: Text(
                    complaint['status'],
                    style: TextStyle(
                      fontSize: rs(12),
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(12)),
            Divider(height: 1, color: const Color(0xFFE2E8F0)),
            SizedBox(height: rh(12)),

            // Summary
            Text(
              complaint['summary'],
              style: TextStyle(
                fontSize: rs(14),
                color: const Color(0xFF4A5568),
              ),
            ),
            SizedBox(height: rh(12)),

            // Footer row with date and view button
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: rs(14),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(6)),
                Text(
                  complaint['date'],
                  style: TextStyle(
                    fontSize: rs(12),
                    color: const Color(0xFF718096),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onViewDetails,
                  child: Text(
                    'View Details',
                    style: TextStyle(
                      fontSize: rs(14),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF3B82F6),
                    ),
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
