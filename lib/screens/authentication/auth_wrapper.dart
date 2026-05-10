import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../config/supabase_config.dart';
import '../../services/auth_service.dart';
import '../admin/admin_dashboard_screen.dart';
import '../Doctor/doctor_home_screen.dart';
import '../patient/home_screen.dart';
import 'landing_screen.dart';

/// Restores the signed-in home after app restart and switches UI on auth changes.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  Widget _screen = const Scaffold(
    body: Center(child: CircularProgressIndicator()),
  );

  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _routeSession(Supabase.instance.client.auth.currentSession);

    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      _routeSession(data.session);
    });
  }

  Future<void> _routeSession(Session? session) async {
    if (!mounted) return;

    if (session?.user == null) {
      setState(() => _screen = const LandingScreen());
      return;
    }

    final user = session!.user;

    try {
      await AuthService.ensureProfileForUser(user);
      await AuthService.ensureDoctorVerificationRecord(user);

      final role =
          await AuthService.resolveRole(user) ?? SupabaseConfig.rolePatient;

      if (!mounted) return;

      if (role == SupabaseConfig.roleAdmin) {
        setState(() => _screen = const AdminDashboardScreen());
      } else if (role == SupabaseConfig.roleDoctor) {
        setState(() => _screen = const DoctorHomeScreen());
      } else {
        setState(() => _screen = const HomeScreen());
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _screen = const LandingScreen());
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _screen;
}
