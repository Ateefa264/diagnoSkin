import 'package:flutter/material.dart';
import 'add_journal_entry_screen.dart';
import '../../services/patient_data_service.dart';
import 'dashboard_screen.dart';
import 'ai_scan_screen.dart';
import 'journal.dart';
import 'book_appointment_screen.dart';
import 'chat_list_screen.dart';
import '../Doctor/doctor_reccomentations_screen.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  int _selectedIndex = 4; // Journal tab active
  bool _loading = true;
  String? _error;

  // ✅ Journal entries stored in a list
  final List<Map<String, dynamic>> _journalEntries = [];

  @override
  void initState() {
    super.initState();
    _loadJournalEntries();
  }

  Future<void> _loadJournalEntries() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await PatientDataService.fetchJournalEntries();
      setState(() {
        _journalEntries
          ..clear()
          ..addAll(
            data.map((e) {
              final mood = (e["mood"] ?? "").toString();
              Color iconColor = Colors.green;
              if (mood == 'Neutral') iconColor = Colors.amber;
              if (mood == 'Sad') iconColor = Colors.red;
              if (mood == 'Stressed') iconColor = Colors.orange;
              return {
                "id": e["id"],
                "title": e["title"] ?? "",
                "subtitle": e["subtitle"] ?? "Today",
                "description": e["description"] ?? "",
                "tags": List<String>.from(e["tags"] ?? []),
                "iconColor": iconColor,
                "mood": mood,
              };
            }),
          );
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _upsertEntry(Map<String, dynamic> entry) async {
    final uid = PatientDataService.currentUserId;
    if (uid == null) {
      throw Exception('No authenticated user session found.');
    }
    await PatientDataService.upsertJournalEntry({
      'id': entry['id'],
      'patient_id': uid,
      'title': entry['title'],
      'subtitle': entry['subtitle'],
      'description': entry['description'],
      'tags': entry['tags'],
      'mood': entry['mood'],
      'entry_date': DateTime.now().toIso8601String(),
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Responsive sizing using MediaQuery
    final double screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth * 0.04;
    final double titleFontSize = screenWidth < 400 ? 16 : 18;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF4A56E2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Text(
                  "DS",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "diagnoSkin",
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  "AI Skin Health Assistant",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.of(context)
                    .push<Map<String, dynamic>>(
                      MaterialPageRoute(
                        builder: (_) => const AddJournalEntryPage(),
                      ),
                    );
                if (result != null) {
                  bool saveOk = false;
                  try {
                    await _upsertEntry(result);
                    saveOk = true;
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Save failed on backend: $e',
                        ),
                        backgroundColor: const Color(0xFFEF4444),
                      ),
                    );
                  }
                  if (saveOk) {
                    await _loadJournalEntries();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Journal entry saved'),
                        backgroundColor: Color(0xFF059669),
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                "New Entry",
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A56E2),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Health Journal",
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFE9EDF4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Text(
                          "Journal Entries",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4A56E2),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // const Expanded(
                  //   child: Center(
                  //     child: Text(
                  //       "Insights",
                  //       style: TextStyle(
                  //         color: Colors.grey,
                  //         fontWeight: FontWeight.w500,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _journalEntries.length,
                      itemBuilder: (context, index) {
                  final entry = _journalEntries[index];
                  return JournalCard(
                    title: entry["title"],
                    subtitle: entry["subtitle"],
                    description: entry["description"],
                    tags: List<String>.from(entry["tags"]),
                    iconColor: entry["iconColor"],
                    onEdit: () async {
                      final result = await Navigator.of(context)
                          .push<Map<String, dynamic>>(
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddJournalEntryPage(initialEntry: entry),
                            ),
                          );
                      if (result != null) {
                        bool saveOk = false;
                        result['id'] = entry['id'];
                        try {
                          await _upsertEntry(result);
                          saveOk = true;
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Update failed on backend: $e'),
                              backgroundColor: const Color(0xFFEF4444),
                            ),
                          );
                        }
                        if (saveOk) {
                          await _loadJournalEntries();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Journal entry updated'),
                              backgroundColor: Color(0xFF059669),
                            ),
                          );
                        }
                      }
                    },
                  );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });

          if (index == 0) {
            // Navigate to Dashboard
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          } else if (index == 1) {
            // Navigate to AI Scan Screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AIScanScreen()),
            );
            if (index == 0) {
              // Navigate to Dashboard
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DashboardScreen(),
                ),
              );
            }
          } else if (index == 2) {
            // Navigate to Doctor Recommendation Page (current page)
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DoctorRecommendationPage(),
              ),
            );
          } else if (index == 3) {
            // Navigate to Chat List Screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatListScreen()),
            );
          } else if (index == 4) {
            // Navigate to Journal Page
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const JournalPage()),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4A5568),
        unselectedItemColor: const Color(0xFF718096),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt_rounded),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_rounded),
            label: 'Doctors',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_rounded),
            label: 'Journal',
          ),
        ],
      ),
    );
  }
}

// ✅ Reusable JournalCard widget
class JournalCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String description;
  final List<String> tags;
  final Color iconColor;
  final VoidCallback? onEdit;

  const JournalCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.tags,
    required this.iconColor,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double textSize = screenWidth < 400 ? 12 : 13;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: textSize + 2,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onEdit,
                child: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 28),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: textSize,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: tags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9EDF4),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          fontSize: textSize,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
