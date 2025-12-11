import 'package:flutter/material.dart';

class DoctorViewAppointmentsPage extends StatefulWidget {
  const DoctorViewAppointmentsPage({super.key});

  @override
  State<DoctorViewAppointmentsPage> createState() =>
      _DoctorViewAppointmentsPageState();
}

class _DoctorViewAppointmentsPageState
    extends State<DoctorViewAppointmentsPage> {
  List<Map<String, dynamic>> appointments = [
    {
      "patient": "Sarah Johnson",
      "reason": "Follow-up",
      "date": "Dec 11, 2025",
      "time": "10:00 AM",
      "type": "Consultation",
      "fee": 0,
      "status": "Upcoming",
      "image": "assets/patient1.png",
    },
    {
      "patient": "Michael Brown",
      "reason": "Follow-up",
      "date": "Dec 10, 2025",
      "time": "11:30 AM",
      "type": "Consultation",
      "fee": 0,
      "status": "Completed",
      "image": "assets/patient2.png",
    },
    // {
    //   "patient": "Emma Wilson",
    //   "reason": "Initial Consultation",
    //   "date": "Dec 5, 2025",
    //   "time": "02:00 PM",
    //   "type": "Video Call",
    //   "fee": 0,
    //   "status": "Cancelled",
    //   "image": "assets/patient3.png",
    // },
  ];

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
                                appt["patient"],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                appt["reason"],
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
                                    "${appt["date"]} • ${appt["time"]}",
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),

                              Row(
                                children: [
                                  Icon(
                                    appt["type"] == "Video Call"
                                        ? Icons.videocam_outlined
                                        : Icons.person_outline,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    appt["type"],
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
                                  appt["status"],
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                appt["status"],
                                style: TextStyle(
                                  color: statusColor(appt["status"]),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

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
