import 'package:flutter/material.dart';

class AddJournalEntryPage extends StatefulWidget {
  final Map<String, dynamic>? initialEntry;
  const AddJournalEntryPage({super.key, this.initialEntry});

  @override
  State<AddJournalEntryPage> createState() => _AddJournalEntryPageState();
}

class _AddJournalEntryPageState extends State<AddJournalEntryPage> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _contentCtrl = TextEditingController();
  final TextEditingController _tagsCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  Color _iconColor = Colors.green;
  String _moodLabel = '';

  @override
  void initState() {
    super.initState();
    final init = widget.initialEntry;
    if (init != null) {
      _titleCtrl.text = (init['title'] ?? '') as String;
      _contentCtrl.text = (init['description'] ?? '') as String;
      final tags = init['tags'];
      if (tags is List) _tagsCtrl.text = tags.join(', ');
      final ic = init['iconColor'];
      if (ic is Color) _iconColor = ic;
      final mood = init['mood'];
      if (mood is String) _moodLabel = mood;
    }
  }

  String _formatSubtitle(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Today';
    }
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickMood() async {
    final selection = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.sentiment_satisfied,
                  color: Colors.green,
                ),
                title: const Text('Happy'),
                onTap: () => Navigator.of(context).pop('Happy'),
              ),
              ListTile(
                leading: const Icon(
                  Icons.sentiment_neutral,
                  color: Colors.amber,
                ),
                title: const Text('Neutral'),
                onTap: () => Navigator.of(context).pop('Neutral'),
              ),
              ListTile(
                leading: const Icon(
                  Icons.sentiment_dissatisfied,
                  color: Colors.red,
                ),
                title: const Text('Sad'),
                onTap: () => Navigator.of(context).pop('Sad'),
              ),
              ListTile(
                leading: const Icon(
                  Icons.sentiment_very_dissatisfied,
                  color: Colors.orange,
                ),
                title: const Text('Stressed'),
                onTap: () => Navigator.of(context).pop('Stressed'),
              ),
            ],
          ),
        );
      },
    );

    if (selection != null) {
      setState(() {
        _moodLabel = selection;
        switch (selection) {
          case 'Happy':
            _iconColor = Colors.green;
            break;
          case 'Neutral':
            _iconColor = Colors.amber;
            break;
          case 'Sad':
            _iconColor = Colors.red;
            break;
          case 'Stressed':
            _iconColor = Colors.orange;
            break;
          default:
            _iconColor = Colors.green;
        }
      });
    }
  }

  void _save() {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    final tagsRaw = _tagsCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a title')));
      return;
    }

    final tags = tagsRaw.isEmpty
        ? <String>[]
        : tagsRaw
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();

    final entry = {
      'title': title,
      'subtitle': _formatSubtitle(_selectedDate),
      'description': content,
      'tags': tags,
      'iconColor': _iconColor,
      'mood': _moodLabel,
    };

    Navigator.of(context).pop(entry);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Journal Entry'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _pickDate,
                    child: Text('Date: ${_formatSubtitle(_selectedDate)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _pickMood,
                    child: Text(_moodLabel.isEmpty ? 'Mood' : _moodLabel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _contentCtrl,
                expands: true,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  labelText: 'Write your entry...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tagsCtrl,
              decoration: const InputDecoration(
                labelText: 'Tags (comma separated)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A56E2),
                ),
                child: const Text('Save Entry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
