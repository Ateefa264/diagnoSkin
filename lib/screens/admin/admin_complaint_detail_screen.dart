import 'package:flutter/material.dart';
import '../../utils/responsive.dart';

class AdminComplaintDetailScreen extends StatelessWidget {
  final String complaintId;

  const AdminComplaintDetailScreen({super.key, required this.complaintId});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    // Mock data - replace with actual data from backend
    final Map<String, dynamic> complaintData = {
      'id': complaintId,
      'userName': 'John Doe',
      'userEmail': 'john.doe@example.com',
      'doctorName': 'Dr. Sarah Johnson',
      'category': 'Wrong diagnosis',
      'description':
          'I visited Dr. Sarah Johnson for a skin condition consultation. The doctor provided a diagnosis that turned out to be incorrect. After getting a second opinion, I found that the initial diagnosis was wrong, which delayed my proper treatment.',
      'status': 'Pending',
      'date': '2024-01-15',
      'attachments': ['screenshot_1.png'],
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Complaint Details',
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
            // Status Badge
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: rw(12),
                vertical: rh(6),
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withOpacity(0.1),
                borderRadius: BorderRadius.circular(rs(12)),
              ),
              child: Text(
                complaintData['status']!,
                style: TextStyle(
                  fontSize: rs(12),
                  color: const Color(0xFFD97706),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: rh(16)),

            // User Information
            Card(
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
                      'Complainant Information',
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(12)),
                    _buildInfoRow(
                      responsive,
                      icon: Icons.person_rounded,
                      label: 'Name',
                      value: complaintData['userName'] as String,
                    ),
                    SizedBox(height: rh(8)),
                    _buildInfoRow(
                      responsive,
                      icon: Icons.email_rounded,
                      label: 'Email',
                      value: complaintData['userEmail'] as String,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: rh(16)),

            // Complaint Details
            Card(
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
                      'Complaint Details',
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(12)),
                    _buildInfoRow(
                      responsive,
                      icon: Icons.category_rounded,
                      label: 'Category',
                      value: complaintData['category'] as String,
                    ),
                    if (complaintData['doctorName'] != null) ...[
                      SizedBox(height: rh(8)),
                      _buildInfoRow(
                        responsive,
                        icon: Icons.local_hospital_rounded,
                        label: 'Doctor',
                        value: complaintData['doctorName'] as String,
                      ),
                    ],
                    SizedBox(height: rh(12)),
                    Divider(height: 1, color: const Color(0xFFE2E8F0)),
                    SizedBox(height: rh(12)),
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: rs(14),
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(8)),
                    Text(
                      complaintData['description'] as String,
                      style: TextStyle(
                        fontSize: rs(14),
                        color: const Color(0xFF4A5568),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: rh(16)),

            // Attachments
            if (complaintData['attachments'] != null &&
                (complaintData['attachments'] as List).isNotEmpty) ...[
              Card(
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
                        'Attachments',
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: rh(12)),
                      ...(complaintData['attachments'] as List<String>).map((
                        file,
                      ) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: rh(8)),
                          child: Container(
                            padding: EdgeInsets.all(rw(12)),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FB),
                              borderRadius: BorderRadius.circular(rs(8)),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.image_rounded,
                                  size: rs(20),
                                  color: const Color(0xFF718096),
                                ),
                                SizedBox(width: rw(12)),
                                Expanded(
                                  child: Text(
                                    file,
                                    style: TextStyle(
                                      fontSize: rs(14),
                                      color: const Color(0xFF4A5568),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.visibility_rounded,
                                    size: rs(18),
                                    color: const Color(0xFF3B82F6),
                                  ),
                                  onPressed: () {
                                    // View attachment
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
              SizedBox(height: rh(16)),
            ],

            // Action Buttons
            if (complaintData['status'] == 'Pending') ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        _handleResolve(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        padding: EdgeInsets.symmetric(vertical: rh(14)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(rs(8)),
                        ),
                      ),
                      child: Text(
                        'Mark as Resolved',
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
                      onPressed: () {
                        _handleDelete(context);
                      },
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
                        'Delete',
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: rh(20)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    Responsive responsive, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rs(double value) => responsive.fromShortest(value);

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

  void _handleResolve(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resolve Complaint'),
        content: const Text(
          'Are you sure you want to mark this complaint as resolved?',
        ),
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
                  content: Text('Complaint marked as resolved'),
                  backgroundColor: Color(0xFF059669),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
            ),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );
  }

  void _handleDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Complaint'),
        content: const Text(
          'Are you sure you want to delete this complaint? This action cannot be undone.',
        ),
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
                  content: Text('Complaint deleted'),
                  backgroundColor: Color(0xFFEF4444),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
