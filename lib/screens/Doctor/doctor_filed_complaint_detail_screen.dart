import 'package:flutter/material.dart';
import '../../utils/responsive.dart';
import '../../widgets/complaint_attachment_display.dart';
import '../../widgets/complaint_comments_section.dart';

/// Detail for a complaint filed by the doctor (patient is the subject).
class DoctorFiledComplaintDetailScreen extends StatelessWidget {
  final Map<String, dynamic> complaint;

  const DoctorFiledComplaintDetailScreen({super.key, required this.complaint});

  Color _statusColor(String? status) {
    if (status == 'Resolved') return const Color(0xFF059669);
    return const Color(0xFFD97706);
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double v) => responsive.fromWidth(v);
    double rh(double v) => responsive.fromHeight(v);
    double rs(double v) => responsive.fromShortest(v);

    final status = complaint['status']?.toString() ?? 'Pending';
    final badgeColor = _statusColor(status);
    final complaintId = complaint['id']?.toString() ?? '';
    final patient = complaint['patientName']?.toString().trim().isNotEmpty == true
        ? complaint['patientName'].toString()
        : 'Patient';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Complaint',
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
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: rw(12),
                vertical: rh(6),
              ),
              decoration: BoxDecoration(
                color: badgeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(rs(12)),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: rs(12),
                  color: badgeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(height: rh(16)),
            _card(
              responsive,
              title: 'Details',
              children: [
                _row(responsive, 'Patient', patient),
                SizedBox(height: rh(10)),
                _row(
                  responsive,
                  'Category',
                  complaint['category']?.toString() ?? '',
                ),
                SizedBox(height: rh(10)),
                _row(
                  responsive,
                  'Submitted',
                  complaint['date']?.toString() ?? '',
                ),
                SizedBox(height: rh(12)),
                Text(
                  'Description',
                  style: TextStyle(
                    fontSize: rs(12),
                    color: const Color(0xFF718096),
                  ),
                ),
                SizedBox(height: rh(6)),
                Text(
                  complaint['description']?.toString() ?? '',
                  style: TextStyle(
                    fontSize: rs(14),
                    color: const Color(0xFF2C3E50),
                    height: 1.45,
                  ),
                ),
                if (complaint['attachment_path'] != null &&
                    complaint['attachment_path'].toString().trim().isNotEmpty) ...[
                  SizedBox(height: rh(12)),
                  ComplaintAttachmentDisplay(
                    attachmentPath: complaint['attachment_path']?.toString(),
                  ),
                ],
              ],
            ),
            if (complaintId.isNotEmpty) ...[
              SizedBox(height: rh(16)),
              ComplaintCommentsSection(complaintId: complaintId),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card(
    Responsive responsive, {
    required String title,
    required List<Widget> children,
  }) {
    double rw(double v) => responsive.fromWidth(v);
    double rh(double v) => responsive.fromHeight(v);
    double rs(double v) => responsive.fromShortest(v);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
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

  Widget _row(Responsive responsive, String label, String value) {
    double rs(double v) => responsive.fromShortest(v);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: responsive.fromWidth(88),
          child: Text(
            label,
            style: TextStyle(
              fontSize: rs(12),
              color: const Color(0xFF718096),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: rs(14),
              fontWeight: FontWeight.w500,
              color: const Color(0xFF2C3E50),
            ),
          ),
        ),
      ],
    );
  }
}
