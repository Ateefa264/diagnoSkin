import 'package:flutter/material.dart';

class PrivacySecurityPage extends StatefulWidget {
  const PrivacySecurityPage({super.key});

  @override
  State<PrivacySecurityPage> createState() => _PrivacySecurityPageState();
}

class _PrivacySecurityPageState extends State<PrivacySecurityPage> {
  bool _analytics = true;
  bool _dataSharing = false;
  bool _biometric = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
        backgroundColor: const Color(0xFF7C3AED),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Privacy Settings',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              title: const Text('Allow analytics'),
              subtitle: const Text('Help us improve Diagnoskin (anonymous)'),
              value: _analytics,
              onChanged: (v) => setState(() => _analytics = v),
            ),
          ),
          Card(
            child: SwitchListTile(
              title: const Text('Share data with doctors'),
              subtitle: const Text('Share your scan history with your doctors'),
              value: _dataSharing,
              onChanged: (v) => setState(() => _dataSharing = v),
            ),
          ),
          Card(
            child: SwitchListTile(
              title: const Text('Enable biometric unlock'),
              subtitle: const Text(
                'Use fingerprint/face to unlock sensitive actions',
              ),
              value: _biometric,
              onChanged: (v) => setState(() => _biometric = v),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Security',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline_rounded),
              title: const Text('Change Password'),
              onTap: () {
                final _formKey = GlobalKey<FormState>();
                final TextEditingController _current = TextEditingController();
                final TextEditingController _new = TextEditingController();
                final TextEditingController _confirm = TextEditingController();

                showDialog(
                  context: context,
                  builder: (context) {
                    bool obscureCurrent = true;
                    bool obscureNew = true;
                    bool obscureConfirm = true;

                    return StatefulBuilder(
                      builder: (context, setStateDialog) {
                        return AlertDialog(
                          title: const Text('Change Password'),
                          content: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextFormField(
                                  controller: _current,
                                  obscureText: obscureCurrent,
                                  decoration: InputDecoration(
                                    labelText: 'Current password',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        obscureCurrent
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                      ),
                                      onPressed: () => setStateDialog(
                                        () => obscureCurrent = !obscureCurrent,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Enter current password'
                                      : null,
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _new,
                                  obscureText: obscureNew,
                                  decoration: InputDecoration(
                                    labelText: 'New password',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        obscureNew
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                      ),
                                      onPressed: () => setStateDialog(
                                        () => obscureNew = !obscureNew,
                                      ),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Enter new password';
                                    }
                                    if (v.length < 6) {
                                      return 'Password must be at least 6 characters';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _confirm,
                                  obscureText: obscureConfirm,
                                  decoration: InputDecoration(
                                    labelText: 'Confirm new password',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        obscureConfirm
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                      ),
                                      onPressed: () => setStateDialog(
                                        () => obscureConfirm = !obscureConfirm,
                                      ),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Confirm new password';
                                    }
                                    if (v != _new.text) {
                                      return 'Passwords do not match';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                if (_formKey.currentState!.validate()) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Password changed successfully',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: const Text('Change'),
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Two-factor Authentication'),
              subtitle: const Text(
                'Protect your account with a second step during sign-in',
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('2FA setup not implemented in this demo'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Privacy settings saved')),
              );
            },
            child: const Text('Save Settings'),
          ),
        ],
      ),
    );
  }
}
