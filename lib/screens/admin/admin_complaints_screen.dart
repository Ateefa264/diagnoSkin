import 'package:flutter/material.dart';
import '../../services/admin_complaints_service.dart';
import '../../utils/responsive.dart';
import 'admin_complaint_detail_screen.dart';

class AdminComplaintsScreen extends StatefulWidget {
  const AdminComplaintsScreen({super.key});

  @override
  State<AdminComplaintsScreen> createState() => _AdminComplaintsScreenState();
}

class _AdminComplaintsScreenState extends State<AdminComplaintsScreen> {
  List<Map<String, dynamic>> _complaints = [];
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
      final list = await AdminComplaintsService.fetchComplaints();
      if (!mounted) return;
      setState(() {
        _complaints = list;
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
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
            tooltip: 'Refresh',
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
                      size: rs(48),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(height: rh(16)),
                    Text(
                      'Could not load complaints',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(16),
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
                    SizedBox(height: rh(20)),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : _complaints.isEmpty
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
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(rw(16)),
                itemCount: _complaints.length,
                itemBuilder: (context, index) {
                  final complaint = _complaints[index];
                  return _buildComplaintCard(
                    context,
                    responsive,
                    complaint: complaint,
                    onViewDetails: () async {
                      final id = complaint['id']?.toString();
                      if (id == null || id.isEmpty) return;
                      final changed = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminComplaintDetailScreen(
                            complaintId: id,
                          ),
                        ),
                      );
                      if (changed == true && mounted) _load();
                    },
                  );
                },
              ),
            ),
    );
  }

  Widget _buildComplaintCard(
    BuildContext context,
    Responsive responsive, {
    required Map<String, dynamic> complaint,
    required VoidCallback onViewDetails,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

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
                        complaint['userName']?.toString() ?? 'Unknown',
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
                    complaint['status']?.toString() ?? '',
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
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            SizedBox(height: rh(12)),
            Text(
              complaint['summary']?.toString() ?? '',
              style: TextStyle(
                fontSize: rs(14),
                color: const Color(0xFF4A5568),
              ),
            ),
            SizedBox(height: rh(12)),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: rs(14),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(6)),
                Text(
                  complaint['date']?.toString() ?? '',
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
