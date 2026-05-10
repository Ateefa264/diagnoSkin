import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/patient_data_service.dart';
import '../../services/call_service.dart';
import '../call_screen.dart';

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

  Color _statusColor(String status) {
    switch (status) {
      case 'Upcoming':
        return const Color(0xFF4A56E2);
      case 'Completed':
        return const Color(0xFF2DB77B);
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Color _statusBgColor(String status) {
    switch (status) {
      case 'Upcoming':
        return const Color(0xFFEEF0FC);
      case 'Completed':
        return const Color(0xFFE6F7F0);
      case 'Cancelled':
        return const Color(0xFFFFEEEE);
      default:
        return Colors.grey.shade100;
    }
  }

  IconData _typeIcon(String? type) {
    if (type == 'Video Call') return Icons.videocam_outlined;
    if (type == 'Chat Consultation') return Icons.chat_outlined;
    return Icons.phone_outlined;
  }

  /// Returns true only if now() falls within the appointment start/end window.
  bool _withinAppointmentWindow(Map<String, dynamic> appt) {
    final start = DateTime.tryParse(
        appt['appointment_start_at']?.toString() ?? '');
    final end = DateTime.tryParse(
        appt['appointment_end_at']?.toString() ?? '');
    if (start == null || end == null) return false;
    final nowUtc = DateTime.now().toUtc();
    return !nowUtc.isBefore(start) && !nowUtc.isAfter(end);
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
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
                            Icons.star_rounded,
                            color: selected >= starIndex
                                ? Colors.amber
                                : Colors.grey.shade300,
                            size: 32,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: commentController,
                      maxLines: 3,
                      enabled: !submitting,
                      decoration: InputDecoration(
                        labelText: 'Remarks (optional)',
                        hintText:
                            'Short feedback; may appear on the doctor\'s profile',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A56E2),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (selected == 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Please select a rating')),
                            );
                            return;
                          }
                          final id = appt['id']?.toString() ?? '';
                          final doctorId =
                              appt['doctor_id']?.toString() ?? '';
                          final patientName =
                              (appt['patient_name'] ?? 'A patient').toString();
                          if (id.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Missing appointment id')),
                            );
                            return;
                          }
                          setStateDialog(() => submitting = true);
                          final messenger = ScaffoldMessenger.of(context);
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
                            messenger.showSnackBar(
                              const SnackBar(content: Text('Rating saved')),
                            );
                          } catch (e) {
                            setStateDialog(() => submitting = false);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  e is Exception
                                      ? e
                                          .toString()
                                          .replaceFirst('Exception: ', '')
                                      : 'Could not save rating',
                                ),
                              ),
                            );
                          }
                        },
                  child: submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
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

  Future<void> _startAudioCall(Map<String, dynamic> appt) async {
    // Guard: only allow calls during the appointment time window
    if (!_withinAppointmentWindow(appt)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can call only during the appointment time window.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final myUserId = Supabase.instance.client.auth.currentUser?.id;
    final doctorId = appt['doctor_id']?.toString() ?? '';
    final doctorName =
        (appt['doctor_name'] ?? appt['name'] ?? 'Doctor').toString();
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
  }

  Future<void> _startVideoCall(Map<String, dynamic> appt) async {
    // Guard: only allow calls during the appointment time window
    if (!_withinAppointmentWindow(appt)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can call only during the appointment time window.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final myUserId = Supabase.instance.client.auth.currentUser?.id;
    final doctorId = appt['doctor_id']?.toString() ?? '';
    final doctorName =
        (appt['doctor_name'] ?? appt['name'] ?? 'Doctor').toString();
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
          const SnackBar(
              content: Text(
                  'Failed to initiate call. Ensure the calls table exists in Supabase.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'My Appointments',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: _loading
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
                        'No Appointments Yet',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      itemCount: appointments.length,
                      itemBuilder: (context, index) {
                        final appt = appointments[index];
                        final status =
                            (appt['status'] ?? '').toString();
                        final doctorName = (appt['doctor_name'] ??
                                appt['name'] ??
                                '')
                            .toString();
                        final specialty =
                            (appt['specialty'] ?? '').toString();
                        final dateStr =
                            (appt['date'] ?? appt['appointment_date'] ?? '')
                                .toString();
                        final timeStr =
                            (appt['time'] ?? appt['appointment_time'] ?? '')
                                .toString();
                        final type = (appt['type'] ?? '').toString();
                        final price = appt['price'] ?? 0;
                        final hasRating = _hasSavedRating(appt);
                        final isCompleted = status == 'Completed';
                        // Calls allowed only for Upcoming appointments within the time window
                        final canCall =
                            status == 'Upcoming' && _withinAppointmentWindow(appt);

                        return _AppointmentCard(
                          doctorName: doctorName,
                          specialty: specialty,
                          dateStr: dateStr,
                          timeStr: timeStr,
                          type: type,
                          typeIcon: _typeIcon(type),
                          price: price,
                          status: status,
                          statusColor: _statusColor(status),
                          statusBgColor: _statusBgColor(status),
                          hasRating: hasRating,
                          ratingValue: _ratingValue(appt),
                          isCompleted: isCompleted,
                          canCall: canCall,
                          onRate: () => _showRatingDialog(index),
                          onVoiceCall: () => _startAudioCall(appt),
                          onVideoCall: () => _startVideoCall(appt),
                        );
                      },
                    ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final String dateStr;
  final String timeStr;
  final String type;
  final IconData typeIcon;
  final dynamic price;
  final String status;
  final Color statusColor;
  final Color statusBgColor;
  final bool hasRating;
  final int ratingValue;
  final bool isCompleted;
  final bool canCall;
  final VoidCallback onRate;
  final VoidCallback onVoiceCall;
  final VoidCallback onVideoCall;

  const _AppointmentCard({
    required this.doctorName,
    required this.specialty,
    required this.dateStr,
    required this.timeStr,
    required this.type,
    required this.typeIcon,
    required this.price,
    required this.status,
    required this.statusColor,
    required this.statusBgColor,
    required this.hasRating,
    required this.ratingValue,
    required this.isCompleted,
    required this.canCall,
    required this.onRate,
    required this.onVoiceCall,
    required this.onVideoCall,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row: avatar | info | price+status ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 26,
                backgroundColor: const Color(0xFFE8EAF6),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFFB0B7D3),
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),

              // Doctor info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctorName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    if (specialty.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        specialty,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    // Date row
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '$dateStr • $timeStr',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    // Type row
                    Row(
                      children: [
                        Icon(typeIcon, size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            type,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Price + status + rate
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'PKR $price',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBgColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                  // Rate button for completed without rating
                  if (isCompleted && !hasRating) ...[
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 30,
                      child: OutlinedButton(
                        onPressed: onRate,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 0),
                          side: BorderSide(
                              color: statusColor.withValues(alpha: 0.6)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          foregroundColor: statusColor,
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                        child: const Text('Rate'),
                      ),
                    ),
                  ],
                  // Stars for completed with rating
                  if (isCompleted && hasRating) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(5, (i) {
                        return Icon(
                          i < ratingValue
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: i < ratingValue
                              ? Colors.amber
                              : Colors.grey.shade300,
                          size: 16,
                        );
                      }),
                    ),
                  ],
                ],
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
          const SizedBox(height: 12),

          // ── Bottom row: Voice + Video buttons ──
          if (!canCall && status == 'Upcoming') ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFFCC02), width: 1),
              ),
              child: Row(
                children: const [
                  Icon(Icons.access_time_rounded,
                      size: 14, color: Color(0xFFB8860B)),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'You can only call during the appointment time window.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF7A5800),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Row(
            children: [
              _CallButton(
                label: 'Voice',
                icon: Icons.phone_outlined,
                borderColor: const Color(0xFF4A56E2),
                textIconColor: const Color(0xFF4A56E2),
                fillColor: Colors.transparent,
                onTap: onVoiceCall,
              ),
              const SizedBox(width: 10),
              _CallButton(
                label: 'Video',
                icon: Icons.videocam_rounded,
                borderColor: const Color(0xFF2DB77B),
                textIconColor: const Color(0xFF2DB77B),
                fillColor: Colors.transparent,
                onTap: onVideoCall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color borderColor;
  final Color textIconColor;
  final Color fillColor;
  final VoidCallback onTap;

  const _CallButton({
    required this.label,
    required this.icon,
    required this.borderColor,
    required this.textIconColor,
    required this.fillColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: fillColor,
          border: Border.all(color: borderColor, width: 1.4),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: textIconColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textIconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
