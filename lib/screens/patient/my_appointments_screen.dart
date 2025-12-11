import 'package:flutter/material.dart';

class MyAppointmentsPage extends StatefulWidget {
  const MyAppointmentsPage({super.key});

  @override
  State<MyAppointmentsPage> createState() => _MyAppointmentsPageState();
}

class _MyAppointmentsPageState extends State<MyAppointmentsPage> {
  List<Map<String, dynamic>> appointments = [
    {
      "name": "Dr. Michael Chen",
      "specialty": "Dermatologist",
      "date": "Dec 13, 2025",
      "time": "10:30 PM",
      "type": "Chat Consultation",
      "price": 100,
      "status": "Upcoming",
      "image": "assets/doctor2.png",
    },
    {
      "name": "Dr. Sarah Johnson",
      "specialty": "Dermatologist",
      "date": "Dec 10, 2025",
      "time": "3:00 PM",
      "type": "Video Call",
      "price": 150,
      "status": "Completed",
      "image": "assets/doctor1.png",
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

  void _showRatingDialog(int index) async {
    int selected = (appointments[index]['rating'] as int?) ?? 0;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Rate ${appointments[index]['name']}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('How would you rate your consultation?'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final starIndex = i + 1;
                      return IconButton(
                        onPressed: () =>
                            setStateDialog(() => selected = starIndex),
                        icon: Icon(
                          Icons.star,
                          color: selected >= starIndex
                              ? Colors.amber
                              : Colors.grey,
                        ),
                      );
                    }),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (selected == 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select a rating')),
                      );
                      return;
                    }
                    setState(() {
                      appointments[index]['rating'] = selected;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Rating submitted')),
                    );
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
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

                        // Status Button + Price + Rating/Action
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

                            // STATUS BUTTON
                            InkWell(
                              onTap: () {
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

                            const SizedBox(height: 8),

                            // Rating or Rate action for completed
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
                                OutlinedButton(
                                  onPressed: () => _showRatingDialog(index),
                                  child: const Text('Rate'),
                                ),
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
