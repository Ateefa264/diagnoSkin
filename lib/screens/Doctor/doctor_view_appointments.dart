import 'package:flutter/material.dart';
import '../../services/doctor_data_service.dart';

class DoctorViewAppointmentsPage extends StatefulWidget {
  const DoctorViewAppointmentsPage({super.key});

  @override
  State<DoctorViewAppointmentsPage> createState() =>
      _DoctorViewAppointmentsPageState();
}

class _DoctorViewAppointmentsPageState
    extends State<DoctorViewAppointmentsPage> {
  List<Map<String, dynamic>> appointments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await DoctorDataService.fetchDoctorAppointments();
      if (!mounted) return;
      setState(() => appointments = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case "Upcoming":
        return const Color(0xFF4A56E2);
      case "Completed":
        return Colors.green;
      case "Cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Appointments')),
        body: Center(child: Text(_error!, style: const TextStyle(color: Colors.red))),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Appointments",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: appointments.isEmpty
            ? const Center(
                child: Text(
                  "No Appointments",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appt = appointments[index];
                  final ratingRemark =
                      appt['rating_comment']?.toString().trim() ?? '';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(.15),
                          spreadRadius: 2,
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFFE6E9F4),
                          child: const Icon(
                            Icons.person_rounded,
                            color: Color(0xFF4A5568),
                          ),
                          //backgroundImage: AssetImage(appt["image"]),
                        ),
                        const SizedBox(width: 12),

                        // Appointment details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (appt["patient_name"] ?? 'Patient').toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                (appt["notes"] ?? 'Consultation').toString(),
                                style: const TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 6),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_month_outlined,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "${appt["appointment_date"]?.toString().split('T').first ?? ''} • ${appt["appointment_time"] ?? ''}",
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),

                              Row(
                                children: [
                                  Icon(
                                    appt["type"] == "Video Call" || appt["type"] == "Video Consultation"
                                        ? Icons.videocam_outlined
                                        : Icons.person_outline,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    (appt["type"] ?? '').toString(),
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Status + Rating
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor(
                                  (appt["status"] ?? 'Upcoming').toString(),
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                (appt["status"] ?? 'Upcoming').toString(),
                                style: TextStyle(
                                  color: statusColor((appt["status"] ?? 'Upcoming').toString()),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                final id = appt['id']?.toString();
                                if (id == null || id.isEmpty) return;
                                await DoctorDataService.updateAppointmentStatus(
                                  appointmentId: id,
                                  status: value,
                                );
                                await _loadAppointments();
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'Upcoming', child: Text('Mark Upcoming')),
                                PopupMenuItem(value: 'Completed', child: Text('Mark Completed')),
                                PopupMenuItem(value: 'Cancelled', child: Text('Mark Cancelled')),
                              ],
                              child: const Text(
                                'Update',
                                style: TextStyle(
                                  color: Color(0xFF4A56E2),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),

                            if (appt["status"] == "Completed") ...[
                              if (appt.containsKey('rating') &&
                                  appt['rating'] != null) ...[
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: Colors.amber,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${appt['rating']}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                if (ratingRemark.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 200,
                                      ),
                                      child: Text(
                                        ratingRemark,
                                        textAlign: TextAlign.end,
                                        style: TextStyle(
                                          fontSize: 12,
                                          height: 1.3,
                                          color: Colors.grey.shade700,
                                        ),
                                      ),
                                    ),
                                  ),
                              ] else ...[
                                const SizedBox.shrink(),
                              ],
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
