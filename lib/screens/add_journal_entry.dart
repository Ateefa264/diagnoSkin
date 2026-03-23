import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddJournalEntryPage extends StatefulWidget {
  final Map<String, dynamic>? initialEntry;

  const AddJournalEntryPage({super.key, this.initialEntry});

  @override
  State<AddJournalEntryPage> createState() => _AddJournalEntryPageState();
}

class _AddJournalEntryPageState extends State<AddJournalEntryPage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  List<String> tagsList = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialEntry != null) {
      titleController.text = widget.initialEntry!['title'];
      descriptionController.text = widget.initialEntry!['description'];
      tagsList = List<String>.from(widget.initialEntry!['tags']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialEntry != null ? "Edit Entry" : "Add Entry"),
        backgroundColor: const Color(0xFF4A56E2),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: "Tags (comma separated)",
              ),
              onChanged: (val) {
                tagsList = val.split(',').map((e) => e.trim()).toList();
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty) return;
                final newEntry = {
                  "title": titleController.text,
                  "subtitle": DateFormat('MMM d, yyyy').format(DateTime.now()),
                  "description": descriptionController.text,
                  "tags": tagsList,
                  "iconColor": Colors.green,
                };
                Navigator.pop(context, newEntry);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A56E2),
              ),
              child: const Text("Save Entry"),
            ),
          ],
        ),
      ),
    );
  }
}
