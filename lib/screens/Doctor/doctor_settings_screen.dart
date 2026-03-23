import 'dart:math';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../authentication/login_screen.dart';

class DoctorSettingsScreen extends StatelessWidget {
  const DoctorSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Responsive spacing (percent-based)
    double rw(double v) => size.width * v / 100;
    double rh(double v) => size.height * v / 100;
    double rs(double v) => min(size.width, size.height) * v / 100;

    // FIXED Text Sizes (balanced)
    const double titleSize = 20;
    const double sectionHeading = 18;
    const double cardTitle = 16;
    const double cardSubtitle = 14;
    const double logoutText = 16;
    const double iconSize = 22;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontSize: titleSize, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: rh(8)),

            // ------------------ Account Settings ------------------
            const Text(
              'Account Settings',
              style: TextStyle(
                fontSize: sectionHeading,
                fontWeight: FontWeight.w600,
                color: Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),

            _buildSettingsCard(
              context,
              icon: Icons.lock_rounded,
              iconSize: iconSize,
              title: 'Change Password',
              subtitle: 'Update your account password',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFF3B82F6),
              onTap: () {},
            ),
            SizedBox(height: rh(10)),

            _buildSettingsCard(
              context,
              icon: Icons.notifications_rounded,
              iconSize: iconSize,
              title: 'Notifications',
              subtitle: 'Manage notification preferences',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFF7C3AED),
              onTap: () {},
            ),

            SizedBox(height: rh(24)),

            // ------------------ App Settings ------------------
            const Text(
              'App Settings',
              style: TextStyle(
                fontSize: sectionHeading,
                fontWeight: FontWeight.w600,
                color: Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),

            _buildSettingsCard(
              context,
              icon: Icons.language_rounded,
              iconSize: iconSize,
              title: 'Language',
              subtitle: 'English (US)',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFF059669),
              onTap: () {},
            ),
            SizedBox(height: rh(10)),

            _buildSettingsCard(
              context,
              icon: Icons.dark_mode_rounded,
              iconSize: iconSize,
              title: 'Theme',
              subtitle: 'Light',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFFD97706),
              onTap: () {},
            ),

            SizedBox(height: rh(24)),

            // ------------------ Privacy Settings ------------------
            const Text(
              'Privacy & Security',
              style: TextStyle(
                fontSize: sectionHeading,
                fontWeight: FontWeight.w600,
                color: Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),

            _buildSettingsCard(
              context,
              icon: Icons.privacy_tip_rounded,
              iconSize: iconSize,
              title: 'Privacy Policy',
              subtitle: 'View our privacy policy',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFF4A5568),
              onTap: () {},
            ),
            SizedBox(height: rh(10)),

            _buildSettingsCard(
              context,
              icon: Icons.description_rounded,
              iconSize: iconSize,
              title: 'Terms of Service',
              subtitle: 'View terms and conditions',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFF4A5568),
              onTap: () {},
            ),

            SizedBox(height: rh(24)),

            // ------------------ Support ------------------
            const Text(
              'Support',
              style: TextStyle(
                fontSize: sectionHeading,
                fontWeight: FontWeight.w600,
                color: Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),

            _buildSettingsCard(
              context,
              icon: Icons.help_outline_rounded,
              iconSize: iconSize,
              title: 'Help & Support',
              subtitle: 'Get help with using the app',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFF3B82F6),
              onTap: () {},
            ),
            SizedBox(height: rh(10)),

            _buildSettingsCard(
              context,
              icon: Icons.info_outline_rounded,
              iconSize: iconSize,
              title: 'About',
              subtitle: 'App version 1.0.0',
              titleSize: cardTitle,
              subtitleSize: cardSubtitle,
              color: const Color(0xFF718096),
              onTap: () {},
            ),

            SizedBox(height: rh(30)),

            // ------------------ Logout Button ------------------
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showLogoutDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFEF4444),
                  padding: EdgeInsets.symmetric(vertical: rh(14)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(rs(14)),
                    side: const BorderSide(
                      color: Color(0xFFEF4444),
                      width: 1.4,
                    ),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: logoutText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: rh(20)),
          ],
        ),
      ),
    );
  }

  // -------------------- SETTINGS CARD --------------------
  Widget _buildSettingsCard(
    BuildContext context, {
    required IconData icon,
    required double iconSize,
    required String title,
    required String subtitle,
    required double titleSize,
    required double subtitleSize,
    required Color color,
    required VoidCallback onTap,
  }) {
    final size = MediaQuery.of(context).size;
    double rw(double v) => size.width * v / 100;
    double rh(double v) => size.height * v / 100;
    double rs(double v) => min(size.width, size.height) * v / 100;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(rs(12)),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(rw(16)),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(rw(10)),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(rs(10)),
                ),
                child: Icon(icon, size: iconSize, color: color),
              ),
              SizedBox(width: rw(16)),

              // TEXT AREA
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(4)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: subtitleSize,
                        color: const Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,
                size: iconSize,
                color: const Color(0xFF718096),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------- LOGOUT DIALOG --------------------
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService.signOut();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
