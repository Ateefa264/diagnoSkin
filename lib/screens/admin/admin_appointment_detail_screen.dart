import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/admin_appointments_service.dart';
import '../../utils/responsive.dart';

class AdminAppointmentDetailScreen extends StatefulWidget {
  final Map<String, dynamic> appointment;

  const AdminAppointmentDetailScreen({super.key, required this.appointment});

  @override
  State<AdminAppointmentDetailScreen> createState() => _AdminAppointmentDetailScreenState();
}

class _AdminAppointmentDetailScreenState extends State<AdminAppointmentDetailScreen> {
  bool _processing = false;

  Future<void> _handleApprove() async {
    setState(() => _processing = true);
    try {
      await AdminAppointmentsService.approvePayment(widget.appointment);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment approved successfully! Chat thread created.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to approve payment: $e')),
      );
      setState(() => _processing = false);
    }
  }

  Future<void> _handleReject() async {
    setState(() => _processing = true);
    try {
      final id = widget.appointment['id'].toString();
      final patientId = widget.appointment['patient_id'].toString();
      final doctorName = widget.appointment['doctor_name'].toString();
      
      await AdminAppointmentsService.rejectPayment(id, patientId, doctorName);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment rejected.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to reject payment: $e')),
      );
      setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    final appointment = widget.appointment;
    final paymentStatus = appointment['payment_status']?.toString() ?? 'Pending Payment';
    String? screenshotUrl = appointment['payment_screenshot_path']?.toString();
    
    if (screenshotUrl != null && screenshotUrl.isNotEmpty && !screenshotUrl.startsWith('http')) {
      screenshotUrl = Supabase.instance.client.storage.from('complaint-attachments').getPublicUrl(screenshotUrl);
    }
    
    final isPending = paymentStatus == 'Pending Payment';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Appointment Details',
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
            // Status Card
            Container(
              padding: EdgeInsets.all(rw(16)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(rs(12)),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Text(
                    'Payment Status:',
                    style: TextStyle(
                      fontSize: rs(14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2C3E50),
                    ),
                  ),
                  SizedBox(width: rw(12)),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: rw(12), vertical: rh(6)),
                    decoration: BoxDecoration(
                      color: isPending
                          ? const Color(0xFFD97706).withOpacity(0.1)
                          : paymentStatus == 'Approved'
                              ? const Color(0xFF059669).withOpacity(0.1)
                              : const Color(0xFFEF4444).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(rs(12)),
                    ),
                    child: Text(
                      paymentStatus,
                      style: TextStyle(
                        fontSize: rs(14),
                        color: isPending
                            ? const Color(0xFFD97706)
                            : paymentStatus == 'Approved'
                                ? const Color(0xFF059669)
                                : const Color(0xFFEF4444),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: rh(16)),

            // Details Card
            Container(
              padding: EdgeInsets.all(rw(16)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(rs(12)),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow('Patient', appointment['patient_name']?.toString() ?? 'N/A', rs),
                  SizedBox(height: rh(12)),
                  _buildDetailRow('Doctor', appointment['doctor_name']?.toString() ?? 'N/A', rs),
                  SizedBox(height: rh(12)),
                  _buildDetailRow('Date', (appointment['appointment_date']?.toString() ?? '').split('T').first, rs),
                  SizedBox(height: rh(12)),
                  _buildDetailRow('Time', appointment['appointment_time']?.toString() ?? 'N/A', rs),
                  SizedBox(height: rh(12)),
                  _buildDetailRow('Price', 'PKR ${appointment['price']?.toString() ?? '0'}', rs),
                ],
              ),
            ),
            SizedBox(height: rh(16)),

            // Screenshot Section
            if (screenshotUrl != null && screenshotUrl.isNotEmpty) ...[
              Text(
                'Payment Screenshot',
                style: TextStyle(
                  fontSize: rs(16),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              SizedBox(height: rh(12)),
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(rs(12)),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(rs(12)),
                  child: Image.network(
                    screenshotUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Padding(
                      padding: EdgeInsets.all(rw(32)),
                      child: Column(
                        children: [
                          Icon(Icons.broken_image_rounded, size: rs(48), color: const Color(0xFF718096)),
                          SizedBox(height: rh(8)),
                          Text(
                            'Could not load screenshot',
                            style: TextStyle(color: const Color(0xFF718096), fontSize: rs(14)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ] else ...[
              Text(
                'No Payment Screenshot Provided',
                style: TextStyle(
                  fontSize: rs(14),
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF718096),
                ),
              ),
            ],
            SizedBox(height: rh(32)),

            // Action Buttons
            if (isPending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _processing ? null : _handleReject,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: rh(14)),
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(rs(8)),
                        ),
                      ),
                      child: _processing
                          ? SizedBox(
                              width: rs(20),
                              height: rs(20),
                              child: const CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFEF4444)),
                            )
                          : Text(
                              'Reject',
                              style: TextStyle(
                                fontSize: rs(16),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFEF4444),
                              ),
                            ),
                    ),
                  ),
                  SizedBox(width: rw(16)),
                  Expanded(
                    child: FilledButton(
                      onPressed: _processing ? null : _handleApprove,
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: rh(14)),
                        backgroundColor: const Color(0xFF059669),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(rs(8)),
                        ),
                      ),
                      child: _processing
                          ? SizedBox(
                              width: rs(20),
                              height: rs(20),
                              child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              'Approve',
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
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, double Function(double) rs) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: rs(80),
          child: Text(
            label,
            style: TextStyle(
              fontSize: rs(14),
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
