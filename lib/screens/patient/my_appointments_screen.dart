import 'package:flutter/material.dart';
import '../../services/patient_data_service.dart';
import '../../services/call_service.dart';
import 'video_call.dart';
import 'chat_list_screen.dart' show CallScreen;

class MyAppointmentsPage extends StatefulWidget {
  const MyAppointmentsPage({super.key});

  @override
  State<MyAppointmentsPage> createState() => _MyAppointmentsPageState();
}

class _MyAppointmentsPageState extends State<MyAppointmentsPage> {
  List<Map<String, dynamic>> appointments = [];
  bool _loading = true;
  String? _error;

  bool _withinAppointmentWindowUtc(Map<String, dynamic> appt) {
    final start = DateTime.tryParse(appt['appointment_start_at']?.toString() ?? '');
    final end = DateTime.tryParse(appt['appointment_end_at']?.toString() ?? '');
    if (start == null || end == null) return false;
    final nowUtc = DateTime.now().toUtc();
    return !nowUtc.isBefore(start) && !nowUtc.isAfter(end);
  }

  Future<void> _tryStartCall({
    required String appointmentId,
    required String callType, // 'voice' | 'video'
    required String counterpartyName,
    required bool isVideo,
    required bool canCallNow,
  }) async {
    if (!canCallNow) {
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

    final res = await CallService.requestCallSession(
      appointmentId: appointmentId,
      callType: callType,
    );

    final allowed = res['allowed'] == true;
    if (!allowed) {
      final reason = res['reason']?.toString() ?? 'Cannot start call';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(reason)),
      );
      return;
    }

    final sessionId = res['session_id']?.toString() ?? '';
    if (sessionId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Call session not returned by backend')),
      );
      return;
    }

    if (!mounted) return;
    if (isVideo) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallPage(
            counterpartyName: counterpartyName,
            sessionId: sessionId,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CallScreen(
            counterpartyName: counterpartyName,
            sessionId: sessionId,
          ),
        ),
      );
    }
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
                  final appointmentId = appt['id']?.toString() ?? '';
                  final doctorName = (appt['doctor_name'] ?? appt['name'] ?? '').toString();
                  final canCall = _withinAppointmentWindowUtc(appt);

                  final remark = appt['status'] == 'Completed' &&
                          _hasSavedRating(appt)
                      ? _ratingCommentText(appt)
                      : null;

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
                        if (appointmentId.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  foregroundColor: const Color(0xFF4A56E2),
                                  side: const BorderSide(color: Color(0xFF4A56E2)),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: canCall
                                    ? () => _tryStartCall(
                                          appointmentId: appointmentId,
                                          callType: 'voice',
                                          counterpartyName: doctorName,
                                          isVideo: false,
                                          canCallNow: canCall,
                                        )
                                    : () => _tryStartCall(
                                          appointmentId: appointmentId,
                                          callType: 'voice',
                                          counterpartyName: doctorName,
                                          isVideo: false,
                                          canCallNow: canCall,
                                        ),
                                icon: const Icon(Icons.call_outlined, size: 16),
                                label: const Text('Voice'),
                              ),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                  foregroundColor: Colors.green,
                                  side: const BorderSide(color: Colors.green),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: canCall
                                    ? () => _tryStartCall(
                                          appointmentId: appointmentId,
                                          callType: 'video',
                                          counterpartyName: doctorName,
                                          isVideo: true,
                                          canCallNow: canCall,
                                        )
                                    : () => _tryStartCall(
                                          appointmentId: appointmentId,
                                          callType: 'video',
                                          counterpartyName: doctorName,
                                          isVideo: true,
                                          canCallNow: canCall,
                                        ),
                                icon: const Icon(Icons.videocam_outlined, size: 16),
                                label: const Text('Video'),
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
                  );
                },
              ),
      ),
    );
  }
}
