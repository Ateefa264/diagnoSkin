import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'edit_profile_screen.dart';
import '../../services/patient_data_service.dart';
import '../../services/auth_service.dart';
import '../privacy&help/help_support_screen.dart';
import '../privacy&help/privacy_security_screen.dart';

class PatientProfileScreen extends StatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  State<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends State<PatientProfileScreen> {
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _stats;
  bool _loading = true;
  String? _error;
  bool _logoutLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  bool _profileHasPhoto() {
    final u = _profile?['avatar_url']?.toString().trim();
    return u != null && u.isNotEmpty;
  }

  ImageProvider? _profileAvatarImage() {
    final u = _profile?['avatar_url']?.toString().trim();
    if (u == null || u.isEmpty) return null;
    return NetworkImage(u);
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await PatientDataService.fetchPatientProfile();
      final stats = await PatientDataService.fetchPatientStats();
      final sessionUser = Supabase.instance.client.auth.currentUser;
      Map<String, dynamic>? displayProfile = profile;
      if (displayProfile == null && sessionUser != null) {
        displayProfile = {
          'full_name':
              (sessionUser.userMetadata?['full_name'] as String?)?.trim() ??
                  sessionUser.email?.split('@').first ??
                  'Patient',
          'email': sessionUser.email ?? '',
          'phone': sessionUser.phone ?? '',
          'avatar_url': sessionUser.userMetadata?['avatar_url'],
          'date_of_birth': null,
          'blood_type': null,
        };
      }
      setState(() {
        _profile = displayProfile;
        _stats = stats;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Text(_error!, style: const TextStyle(color: Colors.red)),
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadProfile,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
            children: [
              // Header with gradient and logo
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4A5568), Color(0xFF6B7280)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      // Logo
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.medical_services_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'diagnoSkin',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Profile Avatar
                      Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: const Color(0xFFE6E9F4),
                              backgroundImage: _profileAvatarImage(),
                              child: _profileHasPhoto()
                                  ? null
                                  : const Icon(
                                      Icons.person_rounded,
                                      size: 50,
                                      color: Color(0xFF4A5568),
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF7C3AED),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        (_profile?['full_name'] ?? 'Patient').toString(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (_profile?['email'] ?? '').toString(),
                        style: TextStyle(fontSize: 14, color: Colors.white70),
                      ),
                      const SizedBox(height: 20),
                      // Stats Row
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              (_stats?['scanCount'] ?? 0).toString(),
                              'Scans',
                            ),
                            Container(
                              height: 30,
                              width: 1,
                              color: Colors.white30,
                            ),
                            _buildStatItem(
                              (_stats?['appointmentCount'] ?? 0).toString(),
                              'Appointments',
                            ),
                            Container(
                              height: 30,
                              width: 1,
                              color: Colors.white30,
                            ),
                            _buildStatItem(
                              (_stats?['healthScore'] ?? 0).toString(),
                              'Health Score',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    // Personal Information
                    const Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.badge_rounded,
                      title: 'Full Name',
                      value: (_profile?['full_name'] ?? '').toString(),
                    ),
                    const SizedBox(height: 8),
                    _buildInfoCard(
                      icon: Icons.email_rounded,
                      title: 'Email',
                      value: (_profile?['email'] ?? '').toString(),
                    ),
                    const SizedBox(height: 8),
                    _buildInfoCard(
                      icon: Icons.phone_rounded,
                      title: 'Phone',
                      value: (_profile?['phone'] ?? '').toString(),
                    ),
                    const SizedBox(height: 8),
                    _buildInfoCard(
                      icon: Icons.cake_rounded,
                      title: 'Date of Birth',
                      value: (_profile?['date_of_birth'] ?? 'Not set').toString(),
                    ),
                    const SizedBox(height: 8),
                    _buildInfoCard(
                      icon: Icons.bloodtype_rounded,
                      title: 'Blood Type',
                      value: (_profile?['blood_type'] ?? 'Not set').toString(),
                    ),
                    const SizedBox(height: 24),

                    // Medical Preferences
                    const Text(
                      'Medical Preferences',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPreferenceCard(
                      icon: Icons.notifications_active_rounded,
                      title: 'Reminder Notifications',
                      subtitle: 'Get notified about skincare routines',
                      value: true,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 8),
                    _buildPreferenceCard(
                      icon: Icons.calendar_today_rounded,
                      title: 'Appointment Reminders',
                      subtitle: '24 hours before appointments',
                      value: true,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 8),
                    _buildPreferenceCard(
                      icon: Icons.insights_rounded,
                      title: 'Weekly Health Reports',
                      subtitle: 'Receive weekly skin health analysis',
                      value: false,
                      onChanged: (value) {},
                    ),
                    const SizedBox(height: 24),

                    // Action Buttons
                    _buildActionButton(
                      icon: Icons.edit_rounded,
                      title: 'Edit Profile',
                      color: const Color(0xFF7C3AED),
                      onTap: () {
                        Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ).then((didUpdate) {
                          if (didUpdate == true) _loadProfile();
                        });
                      },
                    ),
                    // const SizedBox(height: 8),
                    // _buildActionButton(
                    //   icon: Icons.history_rounded,
                    //   title: 'Medical History',
                    //   color: const Color(0xFF3B82F6),
                    //   onTap: () {},
                    // ),
                    const SizedBox(height: 8),
                    _buildActionButton(
                      icon: Icons.security_rounded,
                      title: 'Privacy & Security',
                      color: const Color(0xFF059669),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PrivacySecurityPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    _buildActionButton(
                      icon: Icons.help_rounded,
                      title: 'Help & Support',
                      color: const Color(0xFFD97706),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const HelpSupportPage(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // Logout Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _logoutLoading
                            ? null
                            : () async {
                                setState(() => _logoutLoading = true);
                                try {
                                  await AuthService.signOut();
                                  // Clear pushed routes (e.g. this profile); AuthWrapper
                                  // already shows Landing — overlay routes would hide it.
                                  if (!context.mounted) return;
                                  Navigator.of(context, rootNavigator: true).popUntil(
                                    (route) => route.isFirst,
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Logout failed: ${e.toString()}',
                                      ),
                                      backgroundColor: const Color(0xFFEF4444),
                                    ),
                                  );
                                } finally {
                                  if (mounted) {
                                    setState(() => _logoutLoading = false);
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFEF4444),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                              color: Color(0xFFEF4444),
                              width: 1.5,
                            ),
                          ),
                          elevation: 0,
                        ),
                        child: _logoutLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.logout_rounded),
                                  SizedBox(width: 8),
                                  Text(
                                    'Logout',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE6E9F4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF4A5568)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718096),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2C3E50),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferenceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E8FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFF7C3AED)),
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
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: const Color(0xFF7C3AED),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF718096)),
            ],
          ),
        ),
      ),
    );
  }
}
