import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'doctor_complaint_submission_screen.dart';
import 'doctor_my_filed_complaints_screen.dart';

/// Help & support hub for doctors (mirrors patient [HelpSupportPage] flow).
class DoctorHelpSupportScreen extends StatelessWidget {
  const DoctorHelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = <Map<String, String>>[
      {
        'q': 'How do I manage my availability?',
        'a':
            'Open Manage Schedule from your profile to set slots patients can book.',
      },
      {
        'q': 'Who can I file a complaint about?',
        'a':
            'You can report issues only for patients who have at least one appointment on your schedule.',
      },
      {
        'q': 'How are complaints reviewed?',
        'a':
            'Support reviews submissions in order. You can track status and reply in the thread on each complaint.',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: const Color(0xFF7C3AED),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ...faqs.map(
            (f) => Card(
              child: ListTile(
                title: Text(f['q'] ?? ''),
                subtitle: Text(f['a'] ?? ''),
                trailing: const Icon(Icons.keyboard_arrow_right_rounded),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(f['q'] ?? ''),
                      content: Text(f['a'] ?? ''),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Contact',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.email_outlined,
                color: Color(0xFF374151),
              ),
              title: const Text('support@diagnoskin.app'),
              subtitle: const Text('Typical response within 24 hours'),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.phone_outlined,
                color: Color(0xFF374151),
              ),
              title: const Text('+1 (555) 123-4567'),
              subtitle: const Text('Mon-Fri, 9am - 6pm'),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              if (Supabase.instance.client.auth.currentUser == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Log in to file a complaint.'),
                  ),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DoctorComplaintSubmissionScreen(),
                ),
              );
            },
            icon: const Icon(Icons.report_problem_rounded),
            label: const Text('File a Complaint'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              if (Supabase.instance.client.auth.currentUser == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Log in to see your complaints.'),
                  ),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DoctorMyFiledComplaintsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.list_alt_rounded),
            label: const Text('My complaints'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back'),
          ),
        ],
      ),
    );
  }
}
