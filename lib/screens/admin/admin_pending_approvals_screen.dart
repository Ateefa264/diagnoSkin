import 'package:flutter/material.dart';
import '../../services/admin_doctor_verification_service.dart';
import '../../utils/responsive.dart';
import 'admin_doctor_review_screen.dart';

class AdminPendingApprovalsScreen extends StatefulWidget {
  const AdminPendingApprovalsScreen({super.key});

  @override
  State<AdminPendingApprovalsScreen> createState() =>
      _AdminPendingApprovalsScreenState();
}

class _AdminPendingApprovalsScreenState extends State<AdminPendingApprovalsScreen> {
  List<Map<String, dynamic>> _pendingDoctors = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await AdminDoctorVerificationService.fetchPendingDoctors();
      if (!mounted) return;
      setState(() {
        _pendingDoctors = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    // Mock data - replace with actual data from backend
    final List<Map<String, dynamic>> pendingDoctors = [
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
          'Pending Doctor Approvals',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(rw(24)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: rs(46),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(height: rh(12)),
                    Text(
                      'Could not load pending approvals',
                      style: TextStyle(
                        fontSize: rs(15),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(8)),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(12),
                        color: const Color(0xFF718096),
                      ),
                    ),
                    SizedBox(height: rh(14)),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : _pendingDoctors.isEmpty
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
                    'No pending approvals',
                    style: TextStyle(
                      fontSize: rs(18),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
              padding: EdgeInsets.all(rw(16)),
              itemCount: _pendingDoctors.length,
              itemBuilder: (context, index) {
                final doctor = _pendingDoctors[index];
                return _buildDoctorCard(
                  context,
                  responsive,
                  doctor: doctor,
                  onViewDetails: () async {
                    final changed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AdminDoctorReviewScreen(
                          doctorId: doctor['doctor_id'] as String,
                          doctorName: doctor['name'] as String,
                        ),
                      ),
                    );
                    if (changed == true && mounted) {
                      _load();
                    }
                  },
                );
              },
            ),
            ),
    );
  }

  Widget _buildDoctorCard(
    BuildContext context,
    Responsive responsive, {
    required Map<String, dynamic> doctor,
    required VoidCallback onViewDetails,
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
                        doctor['name']?.toString() ?? 'Doctor',
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: rh(4)),
                      Text(
                        doctor['specialization']?.toString() ?? '—',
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
                    'License: ${doctor['license'] ?? '—'}',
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
                    doctor['phone']?.toString() ?? '—',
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
                onPressed: onViewDetails,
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
