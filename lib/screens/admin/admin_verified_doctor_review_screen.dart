import 'package:flutter/material.dart';
import '../../services/admin_doctor_verification_service.dart';
import '../../services/admin_ratings_service.dart';
import 'admin_doctor_review_screen.dart';

class AdminVerifiedDoctorsScreen extends StatefulWidget {
  const AdminVerifiedDoctorsScreen({super.key});

  @override
  State<AdminVerifiedDoctorsScreen> createState() =>
      _AdminVerifiedDoctorsScreenState();
}

class _AdminVerifiedDoctorsScreenState extends State<AdminVerifiedDoctorsScreen> {
  List<Map<String, dynamic>> _verifiedDoctors = [];
  bool _loading = true;
  String? _error;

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
      final data = await AdminDoctorVerificationService.fetchVerifiedDoctors();
      final ratingByDoctor =
          await AdminRatingsService.fetchDoctorRatingStats();
      if (!mounted) return;
      setState(() {
        _verifiedDoctors = data.map((d) {
          final id = d['doctor_id']?.toString() ?? '';
          final stats = ratingByDoctor[id];
          final avg = stats?['average'];
          final cnt = stats?['count'];
          return {
            ...d,
            'avg_rating': avg is num ? avg.toDouble() : null,
            'rating_count': cnt is int ? cnt : int.tryParse('$cnt') ?? 0,
          };
        }).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // MediaQuery responsive helpers
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final shortestSide = screenWidth < screenHeight
        ? screenWidth
        : screenHeight;

    double rw(double value) => screenWidth * (value / 375);
    double rh(double value) => screenHeight * (value / 812);
    double rs(double value) => shortestSide * (value / 375);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Verified Doctors',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(rw(24)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: rs(46),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(height: rh(12)),
                    Text(
                      'Could not load verified doctors',
                      style: TextStyle(
                        fontSize: rs(15),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(8)),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(12),
                        color: const Color(0xFF718096),
                      ),
                    ),
                    SizedBox(height: rh(14)),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : _verifiedDoctors.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    size: rs(64),
                    color: const Color(0xFF718096),
                  ),
                  SizedBox(height: rh(16)),
                  Text(
                    'No verified doctors',
                    style: TextStyle(
                      fontSize: rs(18),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
              padding: EdgeInsets.all(rw(16)),
              itemCount: _verifiedDoctors.length,
              itemBuilder: (context, index) {
                final doctor = _verifiedDoctors[index];
                return _buildDoctorCard(rw, rh, rs, doctor, context);
              },
            ),
            ),
    );
  }

  Widget _buildDoctorCard(
    double Function(double) rw,
    double Function(double) rh,
    double Function(double) rs,
    Map<String, dynamic> doctor,
    BuildContext context,
  ) {
    final ratingCount = doctor['rating_count'] as int? ?? 0;
    final avgRating = doctor['avg_rating'] as double?;
    final ratingLine = ratingCount == 0 || avgRating == null
        ? 'No patient ratings yet'
        : '${avgRating.toStringAsFixed(1)} / 5 · $ratingCount rating${ratingCount == 1 ? '' : 's'}';

    return Card(
      margin: EdgeInsets.only(bottom: rh(12)),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: rs(24),
                  backgroundColor: const Color(0xFFE6E9F4),
                  child: Icon(
                    Icons.person_rounded,
                    color: const Color(0xFF4A5568),
                    size: rs(24),
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor['name']?.toString() ?? 'Doctor',
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: rh(4)),
                      Text(
                        doctor['specialization']?.toString() ?? '—',
                        style: TextStyle(
                          fontSize: rs(14),
                          color: const Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(16)),
            Divider(height: 1, color: const Color(0xFFE2E8F0)),
            SizedBox(height: rh(12)),
            Row(
              children: [
                Icon(
                  Icons.star_rounded,
                  size: rs(16),
                  color: const Color(0xFFD97706),
                ),
                SizedBox(width: rw(8)),
                Expanded(
                  child: Text(
                    ratingLine,
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(8)),
            Row(
              children: [
                Icon(
                  Icons.badge_rounded,
                  size: rs(16),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(8)),
                Expanded(
                  child: Text(
                    'License: ${doctor['license'] ?? '—'}',
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(8)),
            Row(
              children: [
                Icon(
                  Icons.phone_rounded,
                  size: rs(16),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(8)),
                Expanded(
                  child: Text(
                    doctor['phone']?.toString() ?? '—',
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF4A5568),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(16)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminDoctorReviewScreen(
                        doctorId: doctor['doctor_id'] as String,
                        doctorName: doctor['name']?.toString() ?? 'Doctor',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  padding: EdgeInsets.symmetric(vertical: rh(12)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(rs(8)),
                  ),
                ),
                child: Text(
                  'View Details',
                  style: TextStyle(
                    fontSize: rs(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
