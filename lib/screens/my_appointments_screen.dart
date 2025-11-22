import 'package:flutter/material.dart';

class MyAppointmentsPage extends StatelessWidget {
  const MyAppointmentsPage({super.key});

  final List<Map<String, dynamic>> appointments = const [
    {
      "name": "Dr. Sarah Johnson",
      "specialty": "Dermatologist",
      "date": "Jan 18, 2025",
      "time": "3:00 PM",
      "type": "Video Call",
      "price": 150,
      "status": "Upcoming",
      "image": "assets/doctor1.png",
    },
    {
      "name": "Dr. Michael Chen",
      "specialty": "Dermatologist",
      "date": "Jan 10, 2025",
      "time": "5:30 PM",
      "type": "Chat Consultation",
      "price": 100,
      "status": "Completed",
      "image": "assets/doctor2.png",
    },
    {
      "name": "Dr. Emily Rodriguez",
      "specialty": "Cosmetic Dermatologist",
      "date": "Dec 22, 2024",
      "time": "12:00 PM",
      "type": "Video Call",
      "price": 120,
      "status": "Cancelled",
      "image": "assets/doctor3.png",
    },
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

  IconData typeIcon(String type) {
    if (type == "Video Call") return Icons.videocam_outlined;
    if (type == "Chat Consultation") return Icons.chat_outlined;
    return Icons.wifi_calling_3_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "My Appointments",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: appointments.isEmpty
            ? const Center(
                child: Text(
                  "No Online Appointments Yet",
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
                          backgroundImage: AssetImage(appt["image"]),
                        ),
                        const SizedBox(width: 12),

                        // Doctor details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appt["name"],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                appt["specialty"],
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
                                    typeIcon(appt["type"]),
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

                        // Status Button + Price
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "PKR ${appt["price"]}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),

                            // 🔵 STATUS BUTTON
                            InkWell(
                              onTap: () {
                                // TODO: action on tap
                                // For example:
                                // Navigator.push(context, MaterialPageRoute(builder: (_) => AppointmentDetailPage(appt)));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("${appt["status"]} tapped"),
                                  ),
                                );
                              },
                              child: Container(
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
                            ),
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
