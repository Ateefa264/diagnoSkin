import 'package:flutter/material.dart';
import 'doctor_profile_screen.dart';
import 'doctor_notification_screen.dart';
import 'doctor_schedule_management_screen.dart';
import 'doctor_chat_screen.dart';
import 'doctor_view_appointments.dart';
import 'doctor_my_complaints_screen.dart';
import '../../services/doctor_data_service.dart';
import '../../widgets/call_handler.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({super.key});

  @override
  State<DoctorHomeScreen> createState() => DoctorHomeScreenState();
}

class DoctorHomeScreenState extends State<DoctorHomeScreen> {
  int _currentIndex = 0;

  List<Widget> get _screens => [
    DoctorDashboardScreen(onOpenManageFreeSlots: openManageScheduleTab),
    const DoctorScheduleManagementScreen(),
    const DoctorChatScreen(),
    const DoctorNotificationsScreen(),
  ];

  /// Switches the bottom tab to the schedule / availability screen (index 1).
  void openManageScheduleTab() {
    if (!mounted) return;
    setState(() => _currentIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
          return false;
        }
        return true;
      },
      child: CallHandler(
        child: Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF059669), Color(0xFF10B981)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'DS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'diagnoSkin',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    Text(
                      'Provider Portal',
                      style: TextStyle(fontSize: 11, color: Color(0xFF718096)),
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
                tooltip: 'Profile',
                icon: const Icon(Icons.person_rounded),
                onPressed: () async {
                  final openSchedule = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute<bool>(
                      builder: (context) => const DoctorProfileScreen(),
                    ),
                  );
                  if (!mounted) return;
                  if (openSchedule == true) openManageScheduleTab();
                },
              ),
            ],
          ),
          body: _screens[_currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF059669),
            unselectedItemColor: const Color(0xFF718096),
            selectedFontSize: 12,
            unselectedFontSize: 12,
            elevation: 8,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_rounded),
                label: 'Appointments',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_rounded),
                label: 'Chat',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.notifications_rounded),
                label: 'Notifications',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Doctor Dashboard Screen
class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key, this.onOpenManageFreeSlots});

  /// Opens the in-tab manage schedule screen instead of pushing a route
  /// (avoids losing that screen when the app process or activity is recreated).
  final VoidCallback? onOpenManageFreeSlots;

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _data;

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
      final data = await DoctorDataService.fetchDashboardData();
      if (!mounted) return;
      setState(() => _data = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(_error!, style: const TextStyle(color: Colors.red)),
        ),
      );
    }
    final profile = (_data?['profile'] as Map<String, dynamic>? ?? {});
    final stats = (_data?['stats'] as Map<String, dynamic>? ?? {});
    final todayAppointments =
        (_data?['todayAppointments'] as List?)?.cast<Map<String, dynamic>>() ??
        <Map<String, dynamic>>[];

    final doctorName = (profile['full_name'] ?? 'Doctor').toString();
    final avgRating = (stats['averageRating'] ?? 0.0) as num;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Text(
            'Welcome back, $doctorName!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You have ${todayAppointments.length} appointments today',
            style: TextStyle(fontSize: 16, color: Color(0xFF718096)),
          ),
          const SizedBox(height: 24),

          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.people_rounded,
                  value: '${stats['totalAppointments'] ?? 0}',
                  label: 'Total Appointments',
                  color: const Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.star_rounded,
                  value: avgRating == 0 ? '-' : avgRating.toStringAsFixed(1),
                  label: 'Rating',
                  color: const Color(0xFFD97706),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.calendar_today_rounded,
                  value: '${stats['upcomingAppointments'] ?? 0}',
                  label: 'Upcoming',
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.schedule_rounded,
                  value: '${stats['unreadNotifications'] ?? 0}',
                  label: 'Unread Alerts',
                  color: const Color(0xFF059669),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Actions
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.report_problem_rounded,
            title: 'Complaints',
            description: 'View complaints filed against you and reply',
            color: const Color(0xFFFFEDD5),
            iconColor: const Color(0xFFC2410C),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DoctorMyComplaintsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.calendar_month_rounded,
            title: 'View Appointments',
            description: 'Check your scheduled consultations',
            color: const Color(0xFFDCFDF7),
            iconColor: const Color(0xFF059669),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DoctorViewAppointmentsPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.schedule_rounded,
            title: 'Manage Free Slots',
            description: 'Update your availability',
            color: const Color(0xFFE0E7FF),
            iconColor: const Color(0xFF4F46E5),
            onTap: () {
              if (widget.onOpenManageFreeSlots != null) {
                widget.onOpenManageFreeSlots!();
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        const DoctorScheduleManagementScreen(),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 24),

          // Today's Appointments
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Today\'s Appointments',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C3E50),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DoctorViewAppointmentsPage(),
                    ),
                  );
                },
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (todayAppointments.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No appointments scheduled for today.'),
              ),
            )
          else
            ...todayAppointments.take(3).map((appt) {
              final status = (appt['status'] ?? 'Upcoming').toString();
              final color = status == 'Completed'
                  ? const Color(0xFF059669)
                  : status == 'Cancelled'
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF3B82F6);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildAppointmentCard(
                  patientName: (appt['patient_name'] ?? 'Patient').toString(),
                  time: (appt['appointment_time'] ?? '').toString(),
                  type: (appt['type'] ?? 'Consultation').toString(),
                  status: status,
                  statusColor: color,
                ),
              );
            }),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 24, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFF718096)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentCard({
    required String patientName,
    required String time,
    required String type,
    required String status,
    required Color statusColor,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFE6E9F4),
              child: const Icon(Icons.person_rounded, color: Color(0xFF4A5568)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patientName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$type • $time',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 12,
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
