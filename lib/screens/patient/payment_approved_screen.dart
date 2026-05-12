import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentApprovedScreen extends StatelessWidget {
  final String doctorName;
  final String appointmentType;
  final String appointmentTime;
  final double price;
  final String? screenshotPath;

  const PaymentApprovedScreen({
    super.key,
    required this.doctorName,
    required this.appointmentType,
    required this.appointmentTime,
    required this.price,
    this.screenshotPath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text('Payment Status', style: TextStyle(color: Colors.black87)),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 60),
              ),
              const SizedBox(height: 24),
              Text(
                'Your booking request for Dr. $doctorName ($appointmentType) has been approved.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                'You can now chat with the doctor and attend your appointment at the scheduled time.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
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
                    _paymentInfoRow('Amount to Pay', 'PKR ${price.toStringAsFixed(0)}', isHighlight: true),
                  ],
                ),
              ),
              if (screenshotPath != null) ...[
                const SizedBox(height: 30),
                const Text('Screenshot attached:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    Supabase.instance.client.storage.from('complaint-attachments').getPublicUrl(screenshotPath!),
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A56E2),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Go Back', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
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
