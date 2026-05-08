import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/patient_data_service.dart';
import '../../services/call_service.dart';
import '../call_screen.dart';
import 'book_appointment_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Patient-facing doctor profile (search → detail).
class DoctorPublicProfileScreen extends StatefulWidget {
  const DoctorPublicProfileScreen({
    super.key,
    required this.doctorId,
  });

  final String doctorId;

  @override
  State<DoctorPublicProfileScreen> createState() =>
      _DoctorPublicProfileScreenState();
}

class _DoctorPublicProfileScreenState extends State<DoctorPublicProfileScreen> {
  Map<String, dynamic>? _payload;
  bool _loading = true;
  String? _error;
  final CallService _callService = CallService();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data =
          await PatientDataService.fetchDoctorPublicProfile(widget.doctorId);
      if (!mounted) return;
      if (data == null) {
        setState(() {
          _error =
              'Doctor not found.\n\n'
              'In Supabase SQL Editor, run:\n'
              'docs/SUPABASE_FIX_DOCTOR_PROFILE_ACCESS.sql\n\n'
              'That adds RLS so patients can read doctor profiles and '
              'installs get_doctor_public_profile (ratings/reviews).';
        });
      } else {
        setState(() => _payload = data);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _dateLabel(dynamic raw) {
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw.toString());
    if (dt == null) return '';
    return DateFormat.yMMMd().format(dt.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text('Doctor profile'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C3E50),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ),
                )
              : _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final payload = _payload;
    if (payload == null) {
      return const Center(child: Text('No data'));
    }
    final profileRaw = payload['profile'];
    final Map<String, dynamic> profile = profileRaw is Map<String, dynamic>
        ? profileRaw
        : profileRaw is Map
            ? Map<String, dynamic>.from(profileRaw)
            : <String, dynamic>{};

    double avg = 0;
    final ar = payload['average_rating'];
    if (ar is num) {
      avg = ar.toDouble();
    } else if (ar != null) {
      avg = double.tryParse(ar.toString()) ?? 0;
    }
    int count = 0;
    final rc = payload['rating_count'];
    if (rc is num) {
      count = rc.round();
    } else if (rc != null) {
      count = int.tryParse(rc.toString()) ?? 0;
    }
    final reviewsRaw = payload['reviews'];
    final reviews = reviewsRaw is List
        ? reviewsRaw
        : <dynamic>[];

    final name = (profile['full_name'] ?? 'Doctor').toString();
    final spec = (profile['specialization'] ?? '—').toString();
    final years = profile['years_of_practice'];
    final yearsLabel = years == null
        ? '—'
        : '${years.toString()} ${years == 1 ? 'year' : 'years'}';
    final avatar = profile['avatar_url']?.toString().trim();
    final phone = profile['phone']?.toString().trim() ?? '';
    final email = profile['email']?.toString().trim() ?? '';

    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFFE6E9F4),
                  backgroundImage: avatar != null && avatar.isNotEmpty
                      ? NetworkImage(avatar)
                      : null,
                  child: avatar == null || avatar.isEmpty
                      ? const Icon(
                          Icons.person_rounded,
                          size: 40,
                          color: Color(0xFF4A5568),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2C3E50),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        spec,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Color(0xFF718096),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF59E0B),
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            count == 0
                                ? 'No ratings yet'
                                : '${avg.toStringAsFixed(1)} ($count ${count == 1 ? 'rating' : 'ratings'})',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF2C3E50),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _infoTile(
              Icons.workspace_premium_outlined,
              'Years of practice',
              yearsLabel,
            ),
            if (phone.isNotEmpty) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final myUserId = Supabase.instance.client.auth.currentUser?.id;
                  if (myUserId == null) return;

                  try {
                    final call = await _callService.createCall(
                      callerId: myUserId,
                      receiverId: widget.doctorId,
                      isAudioOnly: true,
                    );

                    if (call != null && mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CallScreen(
                            callId: call['id'].toString(),
                            channelName: call['channel_name'],
                            isCaller: true,
                            remoteUserId: name,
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
                child: _infoTile(Icons.wifi_calling_3_outlined, 'In-App Audio Call', phone),
              ),
            ],
            if (email.isNotEmpty) ...[
              const SizedBox(height: 12),
              _infoTile(Icons.email_outlined, 'Email', email),
            ],
            const SizedBox(height: 28),
            const Text(
              'Patient comments',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2C3E50),
              ),
            ),
            const SizedBox(height: 8),
            if (reviews.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'No reviews yet. Ratings and comments appear after completed visits.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF718096),
                    height: 1.4,
                  ),
                ),
              )
            else
              ...reviews.map((r) {
                if (r is! Map) return const SizedBox.shrink();
                final rm = Map<String, dynamic>.from(r);
                final stars = (rm['stars'] as num?)?.round() ?? 0;
                final comment = rm['comment']?.toString();
                final dateStr = _dateLabel(rm['date']);
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (i) => Icon(
                              Icons.star_rounded,
                              size: 18,
                              color: i < stars
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          const Spacer(),
                          if (dateStr.isNotEmpty)
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                        ],
                      ),
                      if (comment != null && comment.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          comment,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF334155),
                            height: 1.35,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 6),
                        const Text(
                          'Star rating only',
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final myUserId = Supabase.instance.client.auth.currentUser?.id;
                  if (myUserId == null) return;

                  try {
                    final call = await _callService.createCall(
                      callerId: myUserId,
                      receiverId: widget.doctorId,
                    );

                    if (call != null && mounted) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CallScreen(
                            callId: call['id'].toString(),
                            channelName: call['channel_name'],
                            isCaller: true,
                            remoteUserId: name,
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
                icon: const Icon(Icons.videocam_rounded),
                label: const Text(
                  'Start Video Call',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => BookAppointmentPage(
                        initialDoctorId: widget.doctorId,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A5568),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Book appointment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF64748B)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
