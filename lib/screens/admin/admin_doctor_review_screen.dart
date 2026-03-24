import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/admin_doctor_verification_service.dart';
import '../../utils/responsive.dart';

class AdminDoctorReviewScreen extends StatefulWidget {
  final String doctorId;
  final String doctorName;

  const AdminDoctorReviewScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<AdminDoctorReviewScreen> createState() => _AdminDoctorReviewScreenState();
}

class _AdminDoctorReviewScreenState extends State<AdminDoctorReviewScreen> {
  static const String _doctorDocsBucket = 'doctor-documents';
  Map<String, dynamic>? _doctorData;
  bool _loading = true;
  bool _busy = false;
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
      final data = await AdminDoctorVerificationService.fetchDoctorReviewDetails(
        widget.doctorId,
      );
      if (!mounted) return;
      setState(() {
        _doctorData = data;
        _loading = false;
        if (data == null) _error = 'Doctor verification not found.';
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
          'Doctor Profile Review',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || _doctorData == null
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
                    SizedBox(height: rh(12)),
                    Text(
                      _error ?? 'Could not load doctor details',
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: rh(16)),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : _buildContent(context, responsive),
    );
  }

  Widget _buildContent(BuildContext context, Responsive responsive) {
    final doctorData = _doctorData!;
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    final files = <Map<String, String>>[
      {
        'label': 'Medical License',
        'value': doctorData['medicalLicenseUrl']?.toString() ??
            doctorData['medicalLicenseFile']?.toString() ??
            '—',
      },
      {
        'label': 'Degree Certificate',
        'value': doctorData['degreeCertificateUrl']?.toString() ??
            doctorData['degreeCertificateFile']?.toString() ??
            '—',
      },
      {
        'label': 'CNIC Document',
        'value': doctorData['cnicDocumentUrl']?.toString() ??
            doctorData['cnicDocumentFile']?.toString() ??
            '—',
      },
      {
        'label': 'Specialization Certificate',
        'value': doctorData['specializationCertificateUrl']?.toString() ??
            doctorData['specializationCertificateFile']?.toString() ??
            '—',
      },
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(rw(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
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
                          doctorData['name']?.toString() ?? widget.doctorName,
                          style: TextStyle(
                            fontSize: rs(20),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2C3E50),
                          ),
                        ),
                        SizedBox(height: rh(4)),
                        Text(
                          doctorData['specialization']?.toString() ?? '—',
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
          ),
          SizedBox(height: rh(16)),

          _buildSection(
            context,
            responsive,
            title: 'Contact Information',
            children: [
              _buildInfoRow(
                responsive,
                icon: Icons.email_rounded,
                label: 'Email',
                value: doctorData['email']?.toString() ?? '—',
              ),
              SizedBox(height: rh(12)),
              _buildInfoRow(
                responsive,
                icon: Icons.phone_rounded,
                label: 'Phone',
                value: doctorData['phone']?.toString() ?? '—',
              ),
              SizedBox(height: rh(12)),
              _buildInfoRow(
                responsive,
                icon: Icons.person_outline_rounded,
                label: 'Gender',
                value: doctorData['gender']?.toString() ?? '—',
              ),
            ],
          ),
          SizedBox(height: rh(16)),

          _buildSection(
            context,
            responsive,
            title: 'Professional Information',
            children: [
              _buildInfoRow(
                responsive,
                icon: Icons.badge_rounded,
                label: 'CNIC',
                value: doctorData['cnic']?.toString() ?? '—',
              ),
              SizedBox(height: rh(12)),
              _buildInfoRow(
                responsive,
                icon: Icons.location_on_rounded,
                label: 'Address',
                value: doctorData['address']?.toString() ?? '—',
              ),
              SizedBox(height: rh(12)),
              _buildInfoRow(
                responsive,
                icon: Icons.verified_user_rounded,
                label: 'Status',
                value: doctorData['status']?.toString() ?? 'pending',
              ),
            ],
          ),
          SizedBox(height: rh(16)),

          _buildSection(
            context,
            responsive,
            title: 'Submitted Documents',
            children: files.map((f) {
              return Padding(
                padding: EdgeInsets.only(bottom: rh(8)),
                child: _buildDocRow(
                  responsive,
                  f['label']!,
                  f['value']!,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: rh(24)),

          if ((doctorData['status']?.toString() ?? 'pending') == 'pending')
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _busy ? null : () => _handleApprove(context),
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
                    onPressed: _busy ? null : () => _handleReject(context),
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
    );
  }

  Widget _buildSection(
    BuildContext context,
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

  Widget _buildDocRow(Responsive responsive, String name, String value) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);
    final docRef = value.trim();

    return Container(
      padding: EdgeInsets.all(rw(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FB),
        borderRadius: BorderRadius.circular(rs(8)),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.picture_as_pdf_rounded,
            size: rs(20),
            color: const Color(0xFF718096),
          ),
          SizedBox(width: rw(12)),
          Expanded(
            child: Text(
              '$name: $value',
              style: TextStyle(
                fontSize: rs(14),
                color: const Color(0xFF4A5568),
              ),
            ),
          ),
          SizedBox(width: rw(8)),
          OutlinedButton.icon(
            onPressed: () => _openDocument(docRef),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF3B82F6),
              side: const BorderSide(color: Color(0xFF3B82F6), width: 1.2),
              padding: EdgeInsets.symmetric(horizontal: rw(10), vertical: rh(8)),
              minimumSize: Size(rw(70), rh(34)),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: Icon(
              Icons.visibility_rounded,
              size: rs(14),
              color: const Color(0xFF3B82F6),
            ),
            label: Text(
              'View',
              style: TextStyle(
                fontSize: rs(11),
                color: const Color(0xFF3B82F6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openDocument(String url) async {
    if (url.isEmpty || url == '—') {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No document available for this item.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    var openUrl = url;
    final isHttp = openUrl.startsWith('http://') || openUrl.startsWith('https://');
    if (!isHttp) {
      try {
        openUrl = await Supabase.instance.client.storage
            .from(_doctorDocsBucket)
            .createSignedUrl(openUrl, 60 * 60);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not generate document link. Check storage policies.'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
        return;
      }
    }

    final uri = Uri.tryParse(openUrl);
    if (uri == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid document URL.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    final opened = await launchUrl(uri, mode: LaunchMode.platformDefault);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open document.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    }
  }

  Future<void> _handleApprove(BuildContext context) async {
    await _handleStatusUpdate(
      context,
      status: 'approved',
      title: 'Approve Doctor',
      question: 'Are you sure you want to approve this doctor?',
      successMessage: 'Doctor approved successfully',
      successColor: const Color(0xFF059669),
    );
  }

  Future<void> _handleReject(BuildContext context) async {
    await _handleStatusUpdate(
      context,
      status: 'rejected',
      title: 'Reject Doctor',
      question: 'Are you sure you want to reject this doctor?',
      successMessage: 'Doctor rejected',
      successColor: const Color(0xFFEF4444),
    );
  }

  Future<void> _handleStatusUpdate(
    BuildContext context, {
    required String status,
    required String title,
    required String question,
    required String successMessage,
    required Color successColor,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: successColor,
            ),
            child: Text(status == 'approved' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await AdminDoctorVerificationService.updateVerificationStatus(
        doctorId: widget.doctorId,
        status: status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage),
          backgroundColor: successColor,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
