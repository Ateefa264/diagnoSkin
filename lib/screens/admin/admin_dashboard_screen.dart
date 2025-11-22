import 'package:flutter/material.dart';
import 'admin_pending_approvals_screen.dart';
import 'admin_complaints_screen.dart';
import 'admin_ratings_screen.dart';
import 'admin_manage_users_screen.dart';
import 'admin_verified_doctor_review_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    double w(double v) => width * v;
    double h(double v) => height * v;
    double fs(double v) => width * v; // font scaling by width

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            // Admin Icon Box
            Container(
              width: w(0.09),
              height: w(0.09),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(w(0.02)),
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
                    fontSize: fs(0.045),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            SizedBox(width: w(0.03)),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'diagnoSkin',
                  style: TextStyle(
                    fontSize: fs(0.05),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                Text(
                  'Admin Panel',
                  style: TextStyle(
                    fontSize: fs(0.032),
                    color: const Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(w(0.04)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: h(0.01)),

            Text(
              'Admin Dashboard',
              style: TextStyle(
                fontSize: fs(0.07),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C3E50),
              ),
            ),

            SizedBox(height: h(0.005)),

            Text(
              'Manage doctors, users, and platform operations',
              style: TextStyle(
                fontSize: fs(0.04),
                color: const Color(0xFF718096),
              ),
            ),

            SizedBox(height: h(0.03)),

            // OVERVIEW CARDS (Row 1)
            Row(
              children: [
                Expanded(
                  child: _overviewCard(
                    context,
                    icon: Icons.pending_actions_rounded,
                    title: 'Pending Approvals',
                    value: '12',
                    color: const Color(0xFFD97706),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminPendingApprovalsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: w(0.03)),
                Expanded(
                  child: _overviewCard(
                    context,
                    icon: Icons.verified_user_rounded,
                    title: 'Verified Doctors',
                    value: '247',
                    color: const Color(0xFF059669),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminVerifiedDoctorsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            SizedBox(height: h(0.02)),

            // OVERVIEW CARDS (Row 2)
            Row(
              children: [
                Expanded(
                  child: _overviewCard(
                    context,
                    icon: Icons.people_rounded,
                    title: 'Total Users',
                    value: '1,234',
                    color: const Color(0xFF3B82F6),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminManageUsersScreen(),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: w(0.03)),
                Expanded(
                  child: _overviewCard(
                    context,
                    icon: Icons.report_problem_rounded,
                    title: 'Pending Complaints',
                    value: '8',
                    color: const Color(0xFFEF4444),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminComplaintsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            SizedBox(height: h(0.02)),

            // OVERVIEW CARDS (Row 3)
            Row(
              children: [
                Expanded(
                  child: _overviewCard(
                    context,
                    icon: Icons.star_rounded,
                    title: 'Avg Rating',
                    value: '4.7',
                    color: const Color(0xFF7C3AED),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminRatingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(width: w(0.03)),
                const Expanded(child: SizedBox()),
              ],
            ),

            SizedBox(height: h(0.03)),

            // QUICK ACTIONS TITLE
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: fs(0.06),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF2C3E50),
              ),
            ),

            SizedBox(height: h(0.02)),

            // QUICK ACTION CARDS
            _quickAction(
              context,
              title: 'Review Doctor Approvals',
              subtitle: '12 doctors pending verification',
              icon: Icons.person_add_rounded,
              bgColor: const Color(0xFFDCFDF7),
              iconColor: const Color(0xFF059669),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminPendingApprovalsScreen(),
                  ),
                );
              },
            ),

            SizedBox(height: h(0.015)),

            _quickAction(
              context,
              title: 'Manage Complaints',
              subtitle: '8 complaints need attention',
              icon: Icons.report_rounded,
              bgColor: const Color(0xFFFEE2E2),
              iconColor: const Color(0xFFEF4444),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminComplaintsScreen(),
                  ),
                );
              },
            ),

            SizedBox(height: h(0.015)),

            _quickAction(
              context,
              title: 'View Ratings & Reviews',
              subtitle: 'Monitor doctor ratings',
              icon: Icons.star_rate_rounded,
              bgColor: const Color(0xFFF3E8FF),
              iconColor: const Color(0xFF7C3AED),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminRatingsScreen()),
                );
              },
            ),

            SizedBox(height: h(0.015)),

            _quickAction(
              context,
              title: 'Manage Users',
              subtitle: 'View and manage all users',
              icon: Icons.people_outline_rounded,
              bgColor: const Color(0xFFE0E7FF),
              iconColor: const Color(0xFF3B82F6),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminManageUsersScreen(),
                  ),
                );
              },
            ),

            SizedBox(height: h(0.03)),
          ],
        ),
      ),
    );
  }

  // ------------------------------
  // OVERVIEW CARD WIDGET
  // ------------------------------
  Widget _overviewCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    final width = MediaQuery.of(context).size.width;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(width * 0.03),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(width * 0.03),
        child: Padding(
          padding: EdgeInsets.all(width * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.03),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(width * 0.02),
                ),
                child: Icon(icon, color: color, size: width * 0.07),
              ),
              SizedBox(height: width * 0.04),
              Text(
                value,
                style: TextStyle(
                  fontSize: width * 0.07,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              SizedBox(height: width * 0.01),
              Text(
                title,
                style: TextStyle(
                  fontSize: width * 0.035,
                  color: const Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------
  // QUICK ACTION WIDGET
  // ------------------------------
  Widget _quickAction(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    final width = MediaQuery.of(context).size.width;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(width * 0.03),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(width * 0.03),
        child: Padding(
          padding: EdgeInsets.all(width * 0.04),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.03),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(width * 0.02),
                ),
                child: Icon(icon, color: iconColor, size: width * 0.06),
              ),
              SizedBox(width: width * 0.04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: width * 0.05,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: width * 0.01),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: width * 0.038,
                        color: const Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: const Color(0xFF718096),
                size: width * 0.06,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
