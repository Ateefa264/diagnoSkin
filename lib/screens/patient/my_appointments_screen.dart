import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/patient_data_service.dart';
import '../../services/call_service.dart';
import '../call_screen.dart';
import 'payment_approved_screen.dart';
import 'payment_pending_screen.dart';

class MyAppointmentsPage extends StatefulWidget {
  const MyAppointmentsPage({super.key});

  @override
  State<MyAppointmentsPage> createState() => _MyAppointmentsPageState();
}

class _MyAppointmentsPageState extends State<MyAppointmentsPage> {
  List<Map<String, dynamic>> appointments = [];
  bool _loading = true;
  String? _error;
  final CallService _callService = CallService();

  bool _withinAppointmentWindowUtc(Map<String, dynamic> appt) {
    String startStr = appt['appointment_start_at']?.toString() ?? '';
    String endStr = appt['appointment_end_at']?.toString() ?? '';

    // Strip timezone info to parse the saved local wall-clock time correctly
    if (startStr.endsWith('Z')) startStr = startStr.substring(0, startStr.length - 1);
    if (startStr.contains('+')) startStr = startStr.split('+')[0];
    
    if (endStr.endsWith('Z')) endStr = endStr.substring(0, endStr.length - 1);
    if (endStr.contains('+')) endStr = endStr.split('+')[0];

    final start = DateTime.tryParse(startStr);
    final end = DateTime.tryParse(endStr);
    
    if (start == null || end == null) return false;
    
    final now = DateTime.now();
    return !now.isBefore(start) && !now.isAfter(end);
  }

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
      final data = await PatientDataService.fetchAppointments();
      setState(() => appointments = data);
    } catch (e) {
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

  IconData typeIcon(String type) {
    if (type == "Video Call") return Icons.videocam_outlined;
    if (type == "Chat Consultation") return Icons.chat_outlined;
    return Icons.wifi_calling_3_outlined;
  }

  bool _hasSavedRating(Map<String, dynamic> appt) {
    final r = appt['rating'];
    if (r == null) return false;
    if (r is int) return r >= 1 && r <= 5;
    if (r is num) return r >= 1 && r <= 5;
    final parsed = int.tryParse(r.toString());
    return parsed != null && parsed >= 1 && parsed <= 5;
  }

  int _ratingValue(Map<String, dynamic> appt) {
    final r = appt['rating'];
    if (r is int) return r;
    if (r is num) return r.round();
    return int.tryParse(r?.toString() ?? '') ?? 0;
  }

  String? _ratingCommentText(Map<String, dynamic> appt) {
    final c = appt['rating_comment']?.toString().trim();
    if (c == null || c.isEmpty) return null;
    return c;
  }

  void _showRatingDialog(int index) async {
    final appt = appointments[index];
    int selected = _ratingValue(appt);
    if (selected < 1 || selected > 5) selected = 0;

    final commentController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        bool submitting = false;
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final doctorLabel =
                (appt['doctor_name'] ?? appt['name'] ?? 'your doctor')
                    .toString();

            return AlertDialog(
              title: Text('Rate $doctorLabel'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('How would you rate your consultation?'),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final starIndex = i + 1;
                        return IconButton(
                          onPressed: submitting
                              ? null
                              : () =>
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
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      enabled: !submitting,
                      decoration: const InputDecoration(
                        labelText: 'Remarks (optional)',
                        hintText:
                            'Short feedback; may appear on the doctor\'s public profile',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      submitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (selected == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select a rating'),
                              ),
                            );
                            return;
                          }

                          final id = appt['id']?.toString() ?? '';
                          final doctorId = appt['doctor_id']?.toString() ?? '';
                          final patientName =
                              (appt['patient_name'] ?? 'A patient').toString();

                          if (id.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Missing appointment id'),
                              ),
                            );
                            return;
                          }

                          setStateDialog(() => submitting = true);
                          try {
                            await PatientDataService.submitAppointmentRating(
                              appointmentId: id,
                              doctorId: doctorId,
                              patientDisplayName: patientName,
                              rating: selected,
                              ratingComment: commentController.text,
                            );
                            if (!mounted) return;
                            setState(() {
                              appointments[index]['rating'] = selected;
                              final c = commentController.text.trim();
                              if (c.isNotEmpty) {
                                appointments[index]['rating_comment'] = c;
                              }
                            });
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext);
                            }
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Rating saved'),
                              ),
                            );
                          } catch (e) {
                            setStateDialog(() => submitting = false);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e is Exception
                                      ? e.toString().replaceFirst(
                                            'Exception: ',
                                            '',
                                          )
                                      : 'Could not save rating',
                                ),
                              ),
                            );
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) => commentController.dispose());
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
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red),
                ),
              )
            : appointments.isEmpty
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

                  final remark = appt['status'] == 'Completed' &&
                          _hasSavedRating(appt)
                      ? _ratingCommentText(appt)
                      : null;

                  return GestureDetector(
                    onTap: () {
                      final pStatus = appt['payment_status'];
                      final price = double.tryParse(appt['price']?.toString() ?? '0') ?? 0.0;
                      final doctorName = (appt["doctor_name"] ?? appt["name"] ?? 'Doctor').toString();
                      final appointmentType = (appt["type"] ?? '').toString();
                      final appointmentTime = (appt["time"] ?? appt["appointment_time"] ?? '').toString();
                      final screenshotPath = appt['payment_screenshot_path']?.toString();

                      if (pStatus == 'Approved') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PaymentApprovedScreen(
                              doctorName: doctorName,
                              appointmentType: appointmentType,
                              appointmentTime: appointmentTime,
                              price: price,
                              screenshotPath: screenshotPath,
                            ),
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PaymentPendingScreen(
                              doctorId: appt['doctor_id']?.toString() ?? '',
                              doctorName: doctorName,
                              appointmentDate: DateTime.tryParse(appt['appointment_date']?.toString() ?? '') ?? DateTime.now(),
                              appointmentTime: appointmentTime,
                              appointmentType: appointmentType,
                              price: price,
                              existingAppointmentId: appt['id']?.toString(),
                              existingScreenshotPath: screenshotPath,
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: const Color(0xFFE6E9F4),
                              backgroundImage: appt["image"] != null
                                  ? AssetImage(appt["image"])
                                  : null,
                              child: appt["image"] == null
                                  ? const Icon(Icons.person_rounded)
                                  : null,
                            ),
                            const SizedBox(width: 12),

                            // Doctor details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (appt["doctor_name"] ?? appt["name"] ?? '')
                                        .toString(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    (appt["specialty"] ?? '').toString(),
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
                                      Expanded(
                                        child: Text(
                                          "${appt["date"] ?? appt["appointment_date"]} • ${appt["time"] ?? appt["appointment_time"]}",
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.grey),
                                        ),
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
                                      Expanded(
                                        child: Text(
                                          (appt["type"] ?? '').toString(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: Colors.grey),
                                        ),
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
                                  "PKR ${appt["price"] ?? 0}",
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
                                      SnackBar(content: Text("${appt["status"]}")),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor(
                                        (appt["status"] ?? '').toString(),
                                      ).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      appt["status"],
                                      style: TextStyle(
                                        color: statusColor(
                                          (appt["status"] ?? '').toString(),
                                        ),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),

                                if (appt["payment_status"] != null) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: appt["payment_status"] == 'Approved' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                        appt["payment_status"],
                                        style: TextStyle(
                                          color: appt["payment_status"] == 'Approved' ? Colors.green : Colors.orange,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 8),

                                // Rating or Rate action for completed
                                if (appt["status"] == "Completed") ...[
                                  if (_hasSavedRating(appt)) ...[
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        ...List.generate(5, (i) {
                                          final filled =
                                              i < _ratingValue(appt);
                                          return Icon(
                                            filled
                                                ? Icons.star_rounded
                                                : Icons.star_outline_rounded,
                                            color: filled
                                                ? Colors.amber
                                                : Colors.grey.shade400,
                                            size: 18,
                                          );
                                        }),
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
                        if (appt["status"] == "Upcoming" && (appt["payment_status"] == null || appt["payment_status"] == 'Approved')) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final canCall = _withinAppointmentWindowUtc(appt);
                                    if (!canCall) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'You can call only during the appointment time window.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    final myUserId = Supabase.instance.client.auth.currentUser?.id;
                                    final doctorId = appt['doctor_id']?.toString() ?? '';
                                    final doctorName = (appt["doctor_name"] ?? appt["name"] ?? 'Doctor').toString();
                                    
                                    if (myUserId == null) return;

                                    try {
                                      final call = await _callService.createCall(
                                        callerId: myUserId,
                                        receiverId: doctorId,
                                        isAudioOnly: true,
                                      );

                                      if (call != null && mounted) {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => CallScreen(
                                              callId: call['id'].toString(),
                                              channelName: call['channel_name'],
                                              isCaller: true,
                                              remoteUserId: doctorName,
                                              isAudioOnly: true,
                                            ),
                                          ),
                                        );
                                      } else if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Failed to initiate audio call.')),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Error: ${e.toString()}')),
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.phone_outlined, size: 18, color: Color(0xFF4A56E2)),
                                  label: const Text("Voice", style: TextStyle(color: Color(0xFF4A56E2))),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    side: const BorderSide(color: Color(0xFF4A56E2)),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final canCall = _withinAppointmentWindowUtc(appt);
                                    if (!canCall) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'You can call only during the appointment time window.',
                                          ),
                                        ),
                                      );
                                      return;
                                    }

                                    final myUserId = Supabase.instance.client.auth.currentUser?.id;
                                    final doctorId = appt['doctor_id']?.toString() ?? '';
                                    final doctorName = (appt["doctor_name"] ?? appt["name"] ?? 'Doctor').toString();
                                    
                                    if (myUserId == null) return;

                                    try {
                                      final call = await _callService.createCall(
                                        callerId: myUserId,
                                        receiverId: doctorId,
                                      );

                                      if (call != null && mounted) {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => CallScreen(
                                              callId: call['id'].toString(),
                                              channelName: call['channel_name'],
                                              isCaller: true,
                                              remoteUserId: doctorName,
                                            ),
                                          ),
                                        );
                                      } else if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Failed to initiate call. Ensure the calls table exists in Supabase.')),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('Error: ${e.toString()}')),
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.videocam_outlined, size: 18, color: Colors.green),
                                  label: const Text("Video", style: TextStyle(color: Colors.green)),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    side: const BorderSide(color: Colors.green),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (remark != null) ...[
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  remark,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade800,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
                },
              ),
      ),
    );
  }
}
