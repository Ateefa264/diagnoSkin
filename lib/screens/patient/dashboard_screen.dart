import 'package:flutter/material.dart';
import '../../services/patient_data_service.dart';
import 'patient_profile_screen.dart';
import 'aichat.dart';
import 'reminder.dart';
import 'history.dart';
import 'book_appointment_screen.dart';
import 'ai_scan_screen.dart';
import 'recommendations_screen.dart';
import 'scan_history_screen.dart';
import '../privacy&help/help_support_screen.dart';
import '../privacy&help/privacy_security_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String, dynamic>> _recentScans = [];
  Map<String, dynamic>? _todayReminder;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final scans = await PatientDataService.fetchScanHistory();
      final reminders = await PatientDataService.fetchReminders();
      setState(() {
        _recentScans = scans.take(2).toList();
        _todayReminder = reminders.isNotEmpty ? reminders.first : null;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          const Text(
            'Welcome back!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'How\'s your skin feeling today?',
            style: TextStyle(fontSize: 16, color: Color(0xFF718096)),
          ),
          const SizedBox(height: 24),

          // ---------------- Decorative Banner Card ----------------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFFEEF2FF), Color(0xFFD6E4FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon / Illustration
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F46E5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Color(0xFF4F46E5),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                // Text Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Your Personal Skincare Companion',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Track your skin, get AI insights, and improve daily care.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---------------- Quick Actions ----------------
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
            icon: Icons.camera_alt_rounded,
            title: 'Skin Scan',
            description: 'Take a photo for AI analysis',
            color: const Color(0xFFF3E8FF),
            iconColor: const Color(0xFF7C3AED),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AIScanScreen()),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.calendar_today_rounded,
            title: 'Book Appointment',
            description: 'Consult with dermatologists',
            color: const Color(0xFFDCFDF7),
            iconColor: const Color(0xFF059669),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BookAppointmentPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.lightbulb_rounded,
            title: 'Recommendations',
            description: 'Get personalized skin tips',
            color: const Color(0xFFFEF3C7),
            iconColor: const Color(0xFFD97706),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RecommendationsPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.person_rounded,
            title: 'View Profile',
            description: 'Manage your account settings',
            color: const Color(0xFFE0E7FF),
            iconColor: const Color(0xFF4F46E5),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PatientProfileScreen(),
                ),
              );
            },
          ),
          // const SizedBox(height: 12),
          // _buildQuickActionCard(
          //   context,
          //   icon: Icons.chat_bubble_rounded,
          //   title: 'AI Chat',
          //   description: 'Chat with AI assistant',
          //   color: const Color(0xFFE0E7FF),
          //   iconColor: const Color(0xFF7C3AED),
          //   onTap: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(builder: (context) => const ChatScreen()),
          //     );
          //   },
          // ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.privacy_tip_rounded,
            title: 'Privacy & Security',
            description: 'Manage data and security settings',
            color: const Color(0xFFF0F9FF),
            iconColor: const Color(0xFF0369A1),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacySecurityPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildQuickActionCard(
            context,
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            description: 'Get help or contact support',
            color: const Color(0xFFF7FEE7),
            iconColor: const Color(0xFF15803D),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HelpSupportPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // ---------------- Recent Scans ----------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Scans',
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
                      builder: (context) => const ScanHistoryScreen(),
                    ),
                  );
                },
                child: const Text(
                  'View History',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF7C3AED),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_recentScans.isEmpty)
            const Text('No recent scans.')
          else
            ..._recentScans.map(
              (scan) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildRecentScanCard(
                  (scan['result'] ?? 'Unknown').toString(),
                  (scan['date'] ?? scan['created_at'] ?? '').toString(),
                  (scan['confidence'] is int)
                      ? scan['confidence'] as int
                      : int.tryParse('${scan['confidence'] ?? 0}') ?? 0,
                ),
              ),
            ),
          const SizedBox(height: 8),

          // ---------------- Today's Reminders ----------------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Today\'s Reminders',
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
                      builder: (context) => const RemindersPage(),
                    ),
                  );
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFD97706),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RemindersPage()),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFACC15)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (_todayReminder?['title'] ?? 'No reminder').toString(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF92400E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          (_todayReminder?['desc'] ?? 'You are all caught up.')
                              .toString(),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFFA16207),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFFD97706),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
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
    VoidCallback? onTap,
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

  Widget _buildRecentScanCard(String result, String date, int confidence) {
    final isNormal = result == 'Normal';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date,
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
                color: isNormal
                    ? const Color(0xFFE6E9F4)
                    : const Color(0xFFF1F3F7),
                borderRadius: BorderRadius.circular(16),
              ),
              // child: Text(
              //   '$confidence% confident',
              //   style: TextStyle(
              //     fontSize: 12,
              //     color: isNormal
              //         ? const Color(0xFF4A5568)
              //         : const Color(0xFF718096),
              //     fontWeight: FontWeight.w500,
              //   ),
              // ),
            ),
          ],
        ),
      ),
    );
  }
}
