import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../utils/complaint_attachment_pick.dart';
import '../../services/patient_data_service.dart';

class PaymentPendingScreen extends StatefulWidget {
  final String doctorId;
  final String doctorName;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String appointmentType;
  final double price;
  final String? existingAppointmentId;
  final String? existingScreenshotPath;

  const PaymentPendingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.appointmentDate,
    required this.appointmentTime,
    required this.appointmentType,
    required this.price,
    this.existingAppointmentId,
    this.existingScreenshotPath,
  });

  @override
  State<PaymentPendingScreen> createState() => _PaymentPendingScreenState();
}

class _PaymentPendingScreenState extends State<PaymentPendingScreen> {
  Uint8List? _screenshotBytes;
  String? _screenshotName;
  bool _isSubmitting = false;

  Future<void> _pickScreenshot() async {
    final result = await pickComplaintImageBytes(context);
    if (result != null) {
      setState(() {
        _screenshotBytes = result.bytes;
        _screenshotName = result.name;
      });
    }
  }

  Future<String?> _uploadScreenshot(Uint8List bytes, String originalName) async {
    try {
      final ext = originalName.contains('.') ? originalName.split('.').last : 'png';
      final uid = Supabase.instance.client.auth.currentUser!.id;
      final fileName = '$uid/payment_${DateTime.now().millisecondsSinceEpoch}.$ext';
      final storage = Supabase.instance.client.storage;
      await storage.from('complaint-attachments').uploadBinary(fileName, bytes);
      return fileName;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload screenshot: $e')),
        );
      }
      return null;
    }
  }

  Future<void> _submitBooking() async {
    if (_screenshotBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload a screenshot of your payment.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final screenshotPath = await _uploadScreenshot(_screenshotBytes!, _screenshotName ?? 'screenshot.png');
      if (screenshotPath == null) {
        setState(() => _isSubmitting = false);
        return;
      }

      if (widget.existingAppointmentId != null) {
        // Update existing appointment
        await Supabase.instance.client.from('appointments').update({
          'payment_screenshot_path': screenshotPath,
        }).eq('id', widget.existingAppointmentId!);
      } else {
        // Create new appointment
        await PatientDataService.bookAppointment(
          doctorId: widget.doctorId,
          appointmentDate: widget.appointmentDate,
          appointmentTime: widget.appointmentTime,
          appointmentType: widget.appointmentType,
          price: widget.price,
          paymentStatus: 'Pending Payment',
          paymentScreenshotPath: screenshotPath,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.existingAppointmentId != null ? 'Screenshot updated successfully!' : 'Booking submitted and awaiting approval!')),
      );

      // Pop back to the screen before book appointment (Dashboard/Profile)
      Navigator.of(context).popUntil((route) => route.isFirst);

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to book appointment: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text('Payment & Receipt', style: TextStyle(color: Colors.black87)),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.access_time_filled, color: Colors.orange, size: 60),
            const SizedBox(height: 16),
            const Text(
              'Awaiting Payment & Approval',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              widget.existingAppointmentId != null
                  ? 'Your booking request for Dr. ${widget.doctorName} at ${widget.appointmentTime} is awaiting admin approval.'
                  : 'Your booking request for Dr. ${widget.doctorName} at ${widget.appointmentTime} is ready to be submitted.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 30),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment Instructions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  const Text('Please transfer the appointment fee to the following account:'),
                  const SizedBox(height: 16),
                  _paymentInfoRow('Account Name', 'Ateefa Hafeez'),
                  const SizedBox(height: 8),
                  _paymentInfoRow('Account Number', '03341792885'),
                  const SizedBox(height: 8),
                  _paymentInfoRow('Bank/Wallet', 'Sadapay'),
                  const Divider(height: 30),
                  _paymentInfoRow('Amount to Pay', 'PKR ${widget.price.toStringAsFixed(0)}', isHighlight: true),
                ],
              ),
            ),
            const SizedBox(height: 30),
            if (_screenshotBytes != null) ...[
              const Text('Screenshot attached:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(_screenshotBytes!, height: 150, fit: BoxFit.cover),
              ),
              TextButton(
                onPressed: _pickScreenshot,
                child: const Text('Change Screenshot'),
              ),
            ] else if (widget.existingScreenshotPath != null) ...[
              const Text('Screenshot attached:', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  Supabase.instance.client.storage.from('complaint-attachments').getPublicUrl(widget.existingScreenshotPath!),
                  height: 150,
                  fit: BoxFit.cover,
                ),
              ),
              TextButton(
                onPressed: _pickScreenshot,
                child: const Text('Change Screenshot'),
              ),
            ] else ...[
              OutlinedButton.icon(
                onPressed: _pickScreenshot,
                icon: const Icon(Icons.upload_file),
                label: const Text('Upload Payment Screenshot'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A56E2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSubmitting
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(widget.existingAppointmentId != null ? 'Update Screenshot' : 'Confirm Booking & Submit', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentInfoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
            fontSize: isHighlight ? 18 : 14,
            color: isHighlight ? const Color(0xFF4A56E2) : Colors.black87,
          ),
        ),
      ],
    );
  }
}
