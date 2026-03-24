import 'package:flutter/material.dart';
import '../../services/admin_complaints_service.dart';
import '../../utils/responsive.dart';
import '../../widgets/complaint_comments_section.dart';

class AdminComplaintDetailScreen extends StatefulWidget {
  final String complaintId;

  const AdminComplaintDetailScreen({super.key, required this.complaintId});

  @override
  State<AdminComplaintDetailScreen> createState() =>
      _AdminComplaintDetailScreenState();
}

class _AdminComplaintDetailScreenState extends State<AdminComplaintDetailScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;
  bool _busy = false;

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
      final row = await AdminComplaintsService.fetchComplaintById(
        widget.complaintId,
      );
      if (!mounted) return;
      setState(() {
        _data = row;
        _loading = false;
        if (row == null) {
          _error = 'Complaint not found or access denied.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Color _statusColor(String? status) {
    if (status == 'Resolved') return const Color(0xFF059669);
    return const Color(0xFFD97706);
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
          'Complaint Details',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (!_loading && _data != null)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _busy ? null : _load,
              tooltip: 'Refresh',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _data == null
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
                      _error ?? 'Not found',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(14),
                        color: const Color(0xFF718096),
                      ),
                    ),
                    SizedBox(height: rh(20)),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go back'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(rw(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBadge(
                    responsive,
                    _data!['status']?.toString() ?? 'Pending',
                  ),
                  SizedBox(height: rh(16)),

                  _buildCard(
                    responsive,
                    title: 'Complainant Information',
                    children: [
                      _buildInfoRow(
                        responsive,
                        icon: Icons.person_rounded,
                        label: 'Name',
                        value: _data!['userName']?.toString() ?? '',
                      ),
                      SizedBox(height: rh(8)),
                      _buildInfoRow(
                        responsive,
                        icon: Icons.email_rounded,
                        label: 'Email',
                        value: _data!['userEmail']?.toString() ?? '',
                      ),
                    ],
                  ),
                  SizedBox(height: rh(16)),

                  _buildCard(
                    responsive,
                    title: 'Complaint Details',
                    children: [
                      _buildInfoRow(
                        responsive,
                        icon: Icons.category_rounded,
                        label: 'Category',
                        value: _data!['category']?.toString() ?? '',
                      ),
                      if (_data!['doctorName'] != null) ...[
                        SizedBox(height: rh(8)),
                        _buildInfoRow(
                          responsive,
                          icon: Icons.local_hospital_rounded,
                          label: 'Doctor',
                          value: _data!['doctorName']!.toString(),
                        ),
                      ],
                      SizedBox(height: rh(12)),
                      const Divider(height: 1, color: Color(0xFFE2E8F0)),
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
                        _data!['description']?.toString() ?? '',
                        style: TextStyle(
                          fontSize: rs(14),
                          color: const Color(0xFF4A5568),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: rh(16)),

                  if (_data!['attachments'] != null &&
                      (_data!['attachments'] as List).isNotEmpty) ...[
                    _buildCard(
                      responsive,
                      title: 'Attachments',
                      children: [
                        ...(_data!['attachments'] as List).map((file) {
                          final name = file.toString();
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
                                    Icons.attach_file_rounded,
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
                                  IconButton(
                                    icon: Icon(
                                      Icons.info_outline_rounded,
                                      size: rs(18),
                                      color: const Color(0xFF3B82F6),
                                    ),
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            name.startsWith('http')
                                                ? 'Open this URL in a browser: $name'
                                                : 'Stored path / filename: $name',
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    SizedBox(height: rh(16)),
                  ],

                  ComplaintCommentsSection(complaintId: widget.complaintId),
                  SizedBox(height: rh(16)),

                  if (_data!['status'] == 'Pending')
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _busy
                                ? null
                                : () => _handleResolve(context),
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
                            onPressed: _busy
                                ? null
                                : () => _handleDelete(context),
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
                  SizedBox(height: rh(20)),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusBadge(Responsive responsive, String status) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);
    final c = _statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: rw(12),
        vertical: rh(6),
      ),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(rs(12)),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: rs(12),
          color: c,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCard(
    Responsive responsive, {
    required String title,
    required List<Widget> children,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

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
                fontSize: rs(16),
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
              const SizedBox(height: 4),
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

  Future<void> _handleResolve(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resolve Complaint'),
        content: const Text(
          'Are you sure you want to mark this complaint as resolved?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
            ),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await AdminComplaintsService.markResolved(widget.complaintId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complaint marked as resolved'),
          backgroundColor: Color(0xFF059669),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to resolve: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Complaint'),
        content: const Text(
          'Are you sure you want to delete this complaint? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await AdminComplaintsService.deleteComplaint(widget.complaintId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Complaint deleted'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
