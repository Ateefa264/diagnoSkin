import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/admin_dashboard_service.dart';
import '../../utils/responsive.dart';
import 'admin_pending_approvals_screen.dart';
import 'admin_complaints_screen.dart';
import 'admin_ratings_screen.dart';
import 'admin_manage_users_screen.dart';
import 'admin_verified_doctor_review_screen.dart';
import 'admin_appointments_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int? _pendingApprovalsCount;
  int? _totalUsersCount;
  int? _verifiedDoctorsCount;
  int? _pendingComplaintsCount;
  int? _pendingPaymentsCount;
  double? _overallAvgRating;
  int _ratedConsultationCount = 0;
  String? _countError;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    try {
      final pending = await AdminDashboardService.fetchPendingApprovalsCount();
      final users = await AdminDashboardService.fetchTotalUsersCount();
      final verified = await AdminDashboardService.fetchVerifiedDoctorsCount();
      final complaints = await AdminDashboardService.fetchPendingComplaintsCount();
      final payments = await AdminDashboardService.fetchPendingPaymentsCount();
      ({double? average, int count}) ratingStats =
          (average: null, count: 0);
      try {
        ratingStats =
            await AdminDashboardService.fetchOverallRatingStats();
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _countError = _countError == null ? e.toString() : '$_countError\n$e';
        });
      }
      if (!mounted) return;
      setState(() {
        _pendingApprovalsCount = pending;
        _totalUsersCount = users;
        _verifiedDoctorsCount = verified;
        _pendingComplaintsCount = complaints;
        _pendingPaymentsCount = payments;
        _overallAvgRating = ratingStats.average;
        _ratedConsultationCount = ratingStats.count;
        _countError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _countError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: rs(32),
              height: rs(32),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(rs(8)),
                gradient: const LinearGradient(
                  colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Text(
                  'A',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: rs(14),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(width: rw(12)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'diagnoSkin',
                  style: TextStyle(
                    fontSize: rs(18),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                Text(
                  'Admin Panel',
                  style: TextStyle(
                    fontSize: rs(11),
                    color: const Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadCounts,
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Log out'),
                  content: const Text(
                    'Do you want to sign out of the admin portal?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                      ),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
              if (ok != true || !context.mounted) return;

              await Supabase.instance.client.auth.signOut();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: rh(8)),
            Text(
              'Admin Dashboard',
              style: TextStyle(
                fontSize: rs(24),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C3E50),
              ),
            ),
            SizedBox(height: rh(4)),
            Text(
              'Manage doctors, users, and platform operations',
              style: TextStyle(
                fontSize: rs(14),
                color: const Color(0xFF718096),
              ),
            ),
            if (_countError != null) ...[
              SizedBox(height: rh(8)),
              Text(
                'Could not refresh counts.',
                style: TextStyle(
                  fontSize: rs(12),
                  color: const Color(0xFFEF4444),
                ),
              ),
            ],
            SizedBox(height: rh(24)),

            // Overview Cards
            Row(
              children: [
                Expanded(
                  child: _buildOverviewCard(
                    context,
                    responsive,
                    icon: Icons.pending_actions_rounded,
                    title: 'Pending Approvals',
                    value: (_pendingApprovalsCount ?? 0).toString(),
                    color: const Color(0xFFD97706),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const AdminPendingApprovalsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: _buildOverviewCard(
                    context,
                    responsive,
                    icon: Icons.verified_user_rounded,
                    title: 'Verified Doctors',
                    value: (_verifiedDoctorsCount ?? 0).toString(),
                    color: const Color(0xFF059669),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminVerifiedDoctorsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(12)),
            Row(
              children: [
                Expanded(
                  child: _buildOverviewCard(
                    context,
                    responsive,
                    icon: Icons.people_rounded,
                    title: 'Total Users',
                    value: (_totalUsersCount ?? 0).toString(),
                    color: const Color(0xFF3B82F6),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminManageUsersScreen(),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: _buildOverviewCard(
                    context,
                    responsive,
                    icon: Icons.report_problem_rounded,
                    title: 'Pending Complaints',
                    value: (_pendingComplaintsCount ?? 0).toString(),
                    color: const Color(0xFFEF4444),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminComplaintsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(12)),
            Row(
              children: [
                Expanded(
                  child: _buildOverviewCard(
                    context,
                    responsive,
                    icon: Icons.star_rounded,
                    title: 'Avg Rating',
                    value: _ratedConsultationCount == 0
                        ? '—'
                        : _overallAvgRating!.toStringAsFixed(1),
                    color: const Color(0xFF7C3AED),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminRatingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: Container(), // Empty for spacing
                ),
              ],
            ),
            SizedBox(height: rh(24)),

            // Quick Actions
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: rs(20),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C3E50),
              ),
            ),
            SizedBox(height: rh(12)),
            _buildQuickActionCard(
              context,
              responsive,
              icon: Icons.person_add_rounded,
              title: 'Review Doctor Approvals',
              subtitle:
                  '${_pendingApprovalsCount ?? 0} doctors pending verification',
              color: const Color(0xFFDCFDF7),
              iconColor: const Color(0xFF059669),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminPendingApprovalsScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: rh(12)),
            _buildQuickActionCard(
              context,
              responsive,
              icon: Icons.report_rounded,
              title: 'Manage Complaints',
              subtitle:
                  '${_pendingComplaintsCount ?? 0} complaints need attention',
              color: const Color(0xFFFEE2E2),
              iconColor: const Color(0xFFEF4444),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminComplaintsScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: rh(12)),
            _buildQuickActionCard(
              context,
              responsive,
              icon: Icons.payment_rounded,
              title: 'Review Pending Payments',
              subtitle: '${_pendingPaymentsCount ?? 0} payments awaiting approval',
              color: const Color(0xFFFEF3C7),
              iconColor: const Color(0xFFD97706),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminAppointmentsScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: rh(12)),
            _buildQuickActionCard(
              context,
              responsive,
              icon: Icons.star_rate_rounded,
              title: 'View Ratings & Reviews',
              subtitle: _ratedConsultationCount == 0
                  ? 'No rated consultations yet'
                  : '$_ratedConsultationCount rated consultation'
                        '${_ratedConsultationCount == 1 ? '' : 's'} · avg '
                        '${_overallAvgRating!.toStringAsFixed(1)} / 5',
              color: const Color(0xFFF3E8FF),
              iconColor: const Color(0xFF7C3AED),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminRatingsScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: rh(12)),
            _buildQuickActionCard(
              context,
              responsive,
              icon: Icons.people_outline_rounded,
              title: 'Manage Users',
              subtitle:
                  'View and manage all users (${_totalUsersCount ?? 0})',
              color: const Color(0xFFE0E7FF),
              iconColor: const Color(0xFF3B82F6),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AdminManageUsersScreen(),
                  ),
                );
              },
            ),
            SizedBox(height: rh(20)),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    BuildContext context,
    Responsive responsive, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(rs(12)),
        child: Padding(
          padding: EdgeInsets.all(rw(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(rw(12)),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(rs(10)),
                ),
                child: Icon(icon, size: rs(24), color: color),
              ),
              SizedBox(height: rh(12)),
              Text(
                value,
                style: TextStyle(
                  fontSize: rs(22),
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              SizedBox(height: rh(4)),
              Text(
                title,
                style: TextStyle(
                  fontSize: rs(12),
                  color: const Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    Responsive responsive, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(rs(12)),
        child: Padding(
          padding: EdgeInsets.all(rw(16)),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(rw(12)),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(rs(8)),
                ),
                child: Icon(icon, color: iconColor, size: rs(20)),
              ),
              SizedBox(width: rw(16)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(4)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: rs(14),
                        color: const Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: const Color(0xFF718096),
                size: rs(20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
