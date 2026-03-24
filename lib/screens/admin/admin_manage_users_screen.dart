import 'package:flutter/material.dart';
import '../../services/admin_users_service.dart';
import '../../utils/responsive.dart';

class AdminManageUsersScreen extends StatefulWidget {
  const AdminManageUsersScreen({super.key});

  @override
  State<AdminManageUsersScreen> createState() => _AdminManageUsersScreenState();
}

class _AdminManageUsersScreenState extends State<AdminManageUsersScreen> {
  List<Map<String, dynamic>> _users = [];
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
      final list = await AdminUsersService.fetchManagedUsers();
      if (!mounted) return;
      setState(() {
        _users = list;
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

  bool _isBlocked(Map<String, dynamic> user) {
    return user['is_blocked'] == true;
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
        title: Text(
          'Manage Users',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
            tooltip: 'Refresh',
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
                      size: rs(48),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(height: rh(12)),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: rs(12)),
                    ),
                    SizedBox(height: rh(16)),
                    FilledButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              ),
            )
          : _users.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline_rounded,
                    size: rs(64),
                    color: const Color(0xFF718096),
                  ),
                  SizedBox(height: rh(16)),
                  Text(
                    'No users found',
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
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(rw(16)),
                itemCount: _users.length,
                itemBuilder: (context, index) {
                  final user = _users[index];
                  return _buildUserCard(
                    context,
                    responsive,
                    user: user,
                  );
                },
              ),
            ),
    );
  }

  Widget _buildUserCard(
    BuildContext context,
    Responsive responsive, {
    required Map<String, dynamic> user,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    final name = user['full_name']?.toString().trim().isNotEmpty == true
        ? user['full_name'] as String
        : 'Unknown';
    final email = user['email']?.toString() ?? '—';
    final role = user['role']?.toString() ?? '';
    final userId = user['id']?.toString();
    final isBlocked = _isBlocked(user);

    return Card(
      margin: EdgeInsets.only(bottom: rh(12)),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: BorderSide(
          color: isBlocked
              ? const Color(0xFFEF4444).withOpacity(0.3)
              : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(16)),
        child: Row(
          children: [
            CircleAvatar(
              radius: rs(24),
              backgroundColor: isBlocked
                  ? const Color(0xFFFEE2E2)
                  : const Color(0xFFE6E9F4),
              child: Icon(
                Icons.person_rounded,
                color: isBlocked
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF4A5568),
                size: rs(24),
              ),
            ),
            SizedBox(width: rw(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: rs(16),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2C3E50),
                          ),
                        ),
                      ),
                      if (isBlocked) ...[
                        SizedBox(width: rw(8)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: rw(8),
                            vertical: rh(2),
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(rs(8)),
                          ),
                          child: Text(
                            'Blocked',
                            style: TextStyle(
                              fontSize: rs(10),
                              color: const Color(0xFFEF4444),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: rh(4)),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF718096),
                    ),
                  ),
                  if (role.isNotEmpty) ...[
                    SizedBox(height: rh(4)),
                    Text(
                      '${role[0].toUpperCase()}${role.substring(1)}',
                      style: TextStyle(
                        fontSize: rs(11),
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Switch(
              value: !isBlocked,
              onChanged: userId == null
                  ? null
                  : (value) {
                      _handleToggleBlock(
                        context,
                        userId: userId,
                        block: !value,
                      );
                    },
              activeThumbColor: const Color(0xFF059669),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleToggleBlock(
    BuildContext context, {
    required String userId,
    required bool block,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(block ? 'Block user' : 'Unblock user'),
        content: Text(
          block
              ? 'This user will be marked as blocked. You can unblock them later.'
              : 'Allow this user to use the app again?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: block
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF059669),
            ),
            child: Text(block ? 'Block' : 'Unblock'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    try {
      await AdminUsersService.setUserBlocked(userId: userId, blocked: block);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(block ? 'User blocked' : 'User unblocked'),
          backgroundColor: block
              ? const Color(0xFFEF4444)
              : const Color(0xFF059669),
        ),
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }
}
