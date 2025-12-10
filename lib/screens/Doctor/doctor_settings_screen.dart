import 'package:flutter/material.dart';
import '../../utils/responsive.dart';

class DoctorSettingsScreen extends StatelessWidget {
  const DoctorSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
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
            // Account Settings
            Text(
              'Account Settings',
              style: TextStyle(
                fontSize: rs(16),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.lock_rounded,
              title: 'Change Password',
              subtitle: 'Update your account password',
              color: const Color(0xFF3B82F6),
              onTap: () {
                // Navigate to change password screen
              },
            ),
            SizedBox(height: rh(8)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.notifications_rounded,
              title: 'Notifications',
              subtitle: 'Manage notification preferences',
              color: const Color(0xFF7C3AED),
              onTap: () {
                // Navigate to notifications settings
              },
            ),
            SizedBox(height: rh(24)),

            // App Settings
            Text(
              'App Settings',
              style: TextStyle(
                fontSize: rs(16),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'English (US)',
              color: const Color(0xFF059669),
              onTap: () {
                // Navigate to language settings
              },
            ),
            SizedBox(height: rh(8)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.dark_mode_rounded,
              title: 'Theme',
              subtitle: 'Light',
              color: const Color(0xFFD97706),
              onTap: () {
                // Navigate to theme settings
              },
            ),
            SizedBox(height: rh(24)),

            // Privacy & Security
            Text(
              'Privacy & Security',
              style: TextStyle(
                fontSize: rs(16),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.privacy_tip_rounded,
              title: 'Privacy Policy',
              subtitle: 'View our privacy policy',
              color: const Color(0xFF4A5568),
              onTap: () {
                // Open privacy policy
              },
            ),
            SizedBox(height: rh(8)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.description_rounded,
              title: 'Terms of Service',
              subtitle: 'View terms and conditions',
              color: const Color(0xFF4A5568),
              onTap: () {
                // Open terms of service
              },
            ),
            SizedBox(height: rh(24)),

            // Support
            Text(
              'Support',
              style: TextStyle(
                fontSize: rs(16),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF718096),
              ),
            ),
            SizedBox(height: rh(12)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              subtitle: 'Get help with using the app',
              color: const Color(0xFF3B82F6),
              onTap: () {
                // Navigate to help screen
              },
            ),
            SizedBox(height: rh(8)),
            _buildSettingsCard(
              context,
              responsive,
              icon: Icons.info_outline_rounded,
              title: 'About',
              subtitle: 'App version 1.0.0',
              color: const Color(0xFF718096),
              onTap: () {
                // Show about dialog
              },
            ),
            SizedBox(height: rh(24)),

            // Logout
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _showLogoutDialog(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFEF4444),
                  padding: EdgeInsets.symmetric(vertical: rh(16)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(rs(12)),
                    side: const BorderSide(
                      color: Color(0xFFEF4444),
                      width: 1.5,
                    ),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded, size: rs(20)),
                    SizedBox(width: rw(8)),
                    Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: rh(20)),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context,
    Responsive responsive, {
    required IconData icon,
    required String title,
    required String subtitle,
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
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(rw(10)),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(rs(8)),
                ),
                child: Icon(icon, size: rs(20), color: color),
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
                        fontSize: rs(13),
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

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Handle logout logic here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully'),
                  backgroundColor: Color(0xFF059669),
                ),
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
