import 'package:flutter/material.dart';
import '../../utils/responsive.dart';

class AdminManageUsersScreen extends StatelessWidget {
  const AdminManageUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    // Mock data - replace with actual data from backend
    final List<Map<String, dynamic>> users = [
      {
        'id': 'user_1',
        'name': 'John Doe',
        'email': 'john.doe@example.com',
        'isBlocked': false,
      },
      {
        'id': 'user_2',
        'name': 'Jane Smith',
        'email': 'jane.smith@example.com',
        'isBlocked': false,
      },
      {
        'id': 'user_3',
        'name': 'Mike Wilson',
        'email': 'mike.wilson@example.com',
        'isBlocked': true,
      },
    ];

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
      ),
      body: users.isEmpty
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
          : ListView.builder(
              padding: EdgeInsets.all(rw(16)),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return _buildUserCard(context, responsive, user: user);
              },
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

    final isBlocked = user['isBlocked'] == true;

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
                      Text(
                        user['name'],
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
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
                    user['email'],
                    style: TextStyle(
                      fontSize: rs(13),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: !isBlocked,
              onChanged: (value) {
                _handleToggleBlock(context, user['id'], !value);
              },
              activeColor: const Color(0xFF059669),
            ),
          ],
        ),
      ),
    );
  }

  void _handleToggleBlock(BuildContext context, String userId, bool block) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(block ? 'Block User' : 'Unblock User'),
        content: Text(
          block
              ? 'Are you sure you want to block this user?'
              : 'Are you sure you want to unblock this user?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    block
                        ? 'User blocked successfully'
                        : 'User unblocked successfully',
                  ),
                  backgroundColor: block
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF059669),
                ),
              );
            },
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
  }
}
