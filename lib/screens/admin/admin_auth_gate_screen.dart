import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../config/supabase_config.dart';
import '../../services/auth_service.dart';
import 'admin_dashboard_screen.dart';
import 'admin_login_screen.dart';

class AdminAuthGateScreen extends StatefulWidget {
  const AdminAuthGateScreen({super.key});

  @override
  State<AdminAuthGateScreen> createState() => _AdminAuthGateScreenState();
}

class _AdminAuthGateScreenState extends State<AdminAuthGateScreen> {
  bool _loading = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _isAdmin = false;
      });
      return;
    }

    try {
      final role =
          await AuthService.resolveRole(user) ?? SupabaseConfig.rolePatient;
      if (role != SupabaseConfig.roleAdmin) {
        await AuthService.signOut();
      }
      if (!mounted) return;
      setState(() {
        _loading = false;
        _isAdmin = role == SupabaseConfig.roleAdmin;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _isAdmin = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return _isAdmin ? const AdminDashboardScreen() : const AdminLoginScreen();
  }
}
