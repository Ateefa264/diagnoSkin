import 'package:flutter/material.dart';
import 'add_reminder_screen.dart';
import '../../services/patient_data_service.dart';

class RemindersPage extends StatefulWidget {
  const RemindersPage({super.key});

  @override
  State<RemindersPage> createState() => _RemindersPageState();
}

class _RemindersPageState extends State<RemindersPage> {
  int selectedIndex = 4; // Default to Journal-like tab

  void onNavTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
    // TODO: add navigation when routes are ready
  }

  final List<Map<String, String>> reminders = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await PatientDataService.fetchReminders();
      setState(() {
        reminders
          ..clear()
          ..addAll(
            data.map(
              (e) => {
                'title': (e['title'] ?? '').toString(),
                'time': (e['time'] ?? '').toString(),
                'date': (e['date'] ?? '').toString(),
                'desc': (e['desc'] ?? '').toString(),
              },
            ),
          );
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // screen size variables
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;

    final double basePadding = w * 0.04; // responsive base spacing
    final double fontScale = w / 480; // scale fonts around 390px width

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.8,
        title: Text(
          'Reminders',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20 * fontScale,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(basePadding),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Center(
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              )
            : ListView.builder(
          itemCount: reminders.length,
          itemBuilder: (context, index) {
            final r = reminders[index];
            return Container(
              margin: EdgeInsets.only(bottom: basePadding * 0.9),
              padding: EdgeInsets.all(basePadding * 0.9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(w * 0.04),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.09),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: w * 0.055,
                    backgroundColor: index == 2
                        ? const Color(0xFFB2DFDB)
                        : const Color(0xFFE1F5FE),
                    child: Icon(
                      index == 1 ? Icons.event_note : Icons.alarm,
                      color: index == 2 ? Colors.teal[800] : Colors.blue[800],
                      size: w * 0.05,
                    ),
                  ),
                  SizedBox(width: w * 0.03),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r['title'] ?? '',
                          style: TextStyle(
                            fontSize: 16 * fontScale,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: h * 0.005),
                        Text(
                          "${r['date']} • ${r['time']}",
                          style: TextStyle(
                            fontSize: 13 * fontScale,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: h * 0.008),
                        Text(
                          r['desc'] ?? '',
                          style: TextStyle(
                            fontSize: 14 * fontScale,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: w * 0.02),
                  IconButton(
                    onPressed: () {
                      // TODO: edit reminder
                    },
                    icon: const Icon(Icons.edit_outlined, color: Colors.grey),
                    iconSize: w * 0.06,
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: h * 0.015),
        child: FloatingActionButton.extended(
          onPressed: () async {
            final result = await Navigator.of(context)
                .push<Map<String, String>>(
                  MaterialPageRoute(builder: (_) => const AddReminderPage()),
                );
            if (result != null) {
              await PatientDataService.createReminder(result);
              setState(() {
                reminders.insert(0, result);
              });
            }
          },
          icon: Icon(Icons.add, size: w * 0.06),
          label: Text(
            'Add Reminder',
            style: TextStyle(fontSize: 15 * fontScale),
          ),
          backgroundColor: const Color(0xFF4A56E2),
        ),
      ),
    );
  }
}
