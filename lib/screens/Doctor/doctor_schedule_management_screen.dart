import 'package:flutter/material.dart';
import '../../services/doctor_data_service.dart';

// --- App theme (align with MaterialApp / patient screens) ---
const Color _kPrimary = Color(0xFF4A5568);
const Color _kPrimaryDark = Color(0xFF2C3E50);
const Color _kAccent = Color(0xFF7C3AED);
const Color _kSuccess = Color(0xFF059669);
const Color _kSurface = Color(0xFFF8F9FB);
const Color _kSlotAvailableColor = _kPrimary;
const Color _kSlotUnavailableColor = Color(0xFFB0B8C4);

// --- Time helpers (labels match DoctorDataService / patient booking) ---

int _compareStartStrings(String a, String b) {
  final ma = _minutesFrom12h(a);
  final mb = _minutesFrom12h(b);
  if (ma == null || mb == null) return a.compareTo(b);
  return ma.compareTo(mb);
}

int? _minutesFrom12h(String label) {
  final m = RegExp(
    r'^(\d{1,2}):(\d{2})\s*(AM|PM)',
    caseSensitive: false,
  ).firstMatch(label.trim());
  if (m == null) return null;
  var h12 = int.tryParse(m.group(1) ?? '') ?? 0;
  final min = int.tryParse(m.group(2) ?? '') ?? 0;
  final ap = (m.group(3) ?? '').toUpperCase();
  int h24;
  if (ap == 'AM') {
    h24 = h12 == 12 ? 0 : h12;
  } else {
    h24 = h12 == 12 ? 12 : h12 + 12;
  }
  return h24 * 60 + min;
}

TimeOfDay? _timeOfDayFrom12h(String label) {
  final mins = _minutesFrom12h(label);
  if (mins == null) return null;
  return TimeOfDay(hour: mins ~/ 60, minute: mins % 60);
}

class _MergedBlock {
  _MergedBlock({
    required this.isRecurring,
    required this.availableDateStr,
    required this.dayOfWeek,
    required this.childRows,
    required this.rangeStartLabel,
    required this.rangeEndLabel,
    this.price = 0.0,
  });

  final bool isRecurring;
  final String availableDateStr;
  final int dayOfWeek;
  final List<Map<String, dynamic>> childRows;
  final String rangeStartLabel;
  final String rangeEndLabel;
  final double price;

  DateTime get selectedDateForEditor {
    if (!isRecurring && availableDateStr.isNotEmpty) {
      final p = DateTime.tryParse(availableDateStr);
      if (p != null) {
        return DateTime(p.year, p.month, p.day);
      }
    }
    return _nextCalendarDateForWeekday(dayOfWeek);
  }

  TimeOfDay get rangeStart =>
      _timeOfDayFrom12h(rangeStartLabel) ?? const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay get rangeEnd =>
      _timeOfDayFrom12h(rangeEndLabel) ?? const TimeOfDay(hour: 10, minute: 0);

  String get rangeLine => '$rangeStartLabel – $rangeEndLabel';
}

DateTime _nextCalendarDateForWeekday(int weekday) {
  var d = DateTime.now();
  d = DateTime(d.year, d.month, d.day);
  for (var i = 0; i < 14; i++) {
    if (d.weekday == weekday) return d;
    d = d.add(const Duration(days: 1));
  }
  return DateTime.now();
}

List<_MergedBlock> _mergeSlotsIntoBlocks(
  List<Map<String, dynamic>> rows,
) {
  // Only show date-specific availability; recurring (no available_date) is hidden.
  final datedRows = rows
      .where((r) => (r['available_date'] ?? '').toString().trim().isNotEmpty)
      .toList();
  if (datedRows.isEmpty) return [];
  final byKey = <String, List<Map<String, dynamic>>>{};
  for (final r in datedRows) {
    final dateStr = (r['available_date'] ?? '').toString().trim();
    final dowRaw = r['day_of_week'];
    final dow = dowRaw is int
        ? dowRaw
        : int.tryParse(dowRaw?.toString() ?? '') ?? 1;
    final key = dateStr.isEmpty ? 'w_$dow' : 'd_$dateStr';
    byKey.putIfAbsent(key, () => []).add(Map<String, dynamic>.from(r));
  }

  final blocks = <_MergedBlock>[];
  for (final list in byKey.values) {
    list.sort(
      (a, b) => _compareStartStrings(
        a['start_time']?.toString() ?? '',
        b['start_time']?.toString() ?? '',
      ),
    );
    var run = <Map<String, dynamic>>[list.first];
    for (var i = 1; i < list.length; i++) {
      final prev = run.last;
      final cur = list[i];
      final prevEnd = (prev['end_time'] ?? '').toString().trim();
      final curStart = (cur['start_time'] ?? '').toString().trim();
      if (prevEnd == curStart) {
        run.add(cur);
      } else {
        blocks.add(_blockFromRun(run));
        run = [cur];
      }
    }
    blocks.add(_blockFromRun(run));
  }

  blocks.sort((a, b) {
    final ca = a.availableDateStr.compareTo(b.availableDateStr);
    if (ca != 0) return ca;
    final ta = _minutesFrom12h(a.rangeStartLabel) ?? 0;
    final tb = _minutesFrom12h(b.rangeStartLabel) ?? 0;
    return ta.compareTo(tb);
  });
  return blocks;
}

_MergedBlock _blockFromRun(List<Map<String, dynamic>> run) {
  if (run.isEmpty) {
    throw ArgumentError('empty run');
  }
  final first = run.first;
  final last = run.last;
  final dateStr = (first['available_date'] ?? '').toString().trim();
  final dowRaw = first['day_of_week'];
  final dow = dowRaw is int
      ? dowRaw
      : int.tryParse(dowRaw?.toString() ?? '') ?? 1;
  return _MergedBlock(
    isRecurring: dateStr.isEmpty,
    availableDateStr: dateStr,
    dayOfWeek: dow,
    childRows: List<Map<String, dynamic>>.from(run),
    rangeStartLabel: (first['start_time'] ?? '').toString().trim(),
    rangeEndLabel: (last['end_time'] ?? '').toString().trim(),
    price: double.tryParse(first['price']?.toString() ?? '0') ?? 0.0,
  );
}

class DoctorScheduleManagementScreen extends StatefulWidget {
  const DoctorScheduleManagementScreen({super.key});

  @override
  State<DoctorScheduleManagementScreen> createState() =>
      _DoctorScheduleManagementScreenState();
}

class _DoctorScheduleManagementScreenState
    extends State<DoctorScheduleManagementScreen> with WidgetsBindingObserver {
  List<Map<String, dynamic>> _slots = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _silentRefresh();
    }
  }

  /// Refreshes slots when returning from background (no full-screen spinner).
  Future<void> _silentRefresh() async {
    if (_loading) return;
    try {
      await DoctorDataService.deletePastAvailabilityRows();
      final rows = await DoctorDataService.fetchAvailability();
      if (!mounted) return;
      setState(() {
        _slots = rows;
        _error = null;
      });
    } catch (_) {}
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await DoctorDataService.deletePastAvailabilityRows();
      final rows = await DoctorDataService.fetchAvailability();
      if (!mounted) return;
      setState(() => _slots = rows);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _dayName(int day) {
    const names = [
      '',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    if (day < 1 || day > 7) return 'Unknown';
    return names[day];
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDateOnly(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _showAddSlotDialog() async {
    DateTime? selectedDate;
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    final priceController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickStart() async {
              final picked = await showTimePicker(
                context: dialogContext,
                initialTime: startTime ?? const TimeOfDay(hour: 9, minute: 0),
              );
              if (picked != null) {
                setDialogState(() => startTime = picked);
              }
            }

            Future<void> pickEnd() async {
              final picked = await showTimePicker(
                context: dialogContext,
                initialTime: endTime ?? const TimeOfDay(hour: 10, minute: 0),
              );
              if (picked != null) {
                setDialogState(() => endTime = picked);
              }
            }

            return AlertDialog(
              title: const Text(
                'Add slots between',
                style: TextStyle(color: _kPrimaryDark),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OutlinedButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDate ?? now,
                          firstDate: DateTime(now.year, now.month, now.day),
                          lastDate: now.add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
                        }
                      },
                      child: Text(
                        selectedDate == null
                            ? 'Select Date'
                            : 'Date: ${_formatDateOnly(selectedDate!)} (${_dayName(selectedDate!.weekday)})',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: pickStart,
                      child: Text(
                        startTime == null
                            ? 'Select Start Time'
                            : 'Start: ${_formatTimeOfDay(startTime!)}',
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: pickEnd,
                      child: Text(
                        endTime == null
                            ? 'Select End Time'
                            : 'End: ${_formatTimeOfDay(endTime!)}',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Appointment Price (PKR)',
                        hintText: 'Max 5000',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (selectedDate == null ||
                        startTime == null ||
                        endTime == null ||
                        priceController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please select date, start, end time, and price.',
                          ),
                        ),
                      );
                      return;
                    }
                    final priceVal = double.tryParse(priceController.text.trim()) ?? 0;
                    if (priceVal < 0 || priceVal > 5000) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Price must be between 0 and 5000 PKR.'),
                        ),
                      );
                      return;
                    }
                    final day = DateTime(
                      selectedDate!.year,
                      selectedDate!.month,
                      selectedDate!.day,
                    );
                    final startDt = DateTime(
                      day.year,
                      day.month,
                      day.day,
                      startTime!.hour,
                      startTime!.minute,
                    );
                    final endDt = DateTime(
                      day.year,
                      day.month,
                      day.day,
                      endTime!.hour,
                      endTime!.minute,
                    );
                    if (!endDt.isAfter(startDt)) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('End time must be after start time.'),
                        ),
                      );
                      return;
                    }
                    final sm = startTime!.hour * 60 + startTime!.minute;
                    final em = endTime!.hour * 60 + endTime!.minute;
                    final pastErr = DoctorDataService.validateNewAvailabilityRange(
                      calendarDay: day,
                      rangeStartMin: sm,
                      rangeEndMinExclusive: em,
                    );
                    if (pastErr != null) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text(pastErr)),
                      );
                      return;
                    }
                    final dateYmd = _formatDateOnly(selectedDate!);
                    final overlap =
                        await DoctorDataService.findAvailabilityRangeOverlapError(
                      availableDateYmd: dateYmd,
                      rangeStartMin: sm,
                      rangeEndMinExclusive: em,
                    );
                    if (overlap != null) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text(overlap)),
                      );
                      return;
                    }
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);
                    if (!mounted) return;
                    Navigator.of(this.context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _GeneratedSlotsPage(
                          selectedDate: selectedDate!,
                          rangeStart: startTime!,
                          rangeEnd: endTime!,
                          formatTimeOfDay: _formatTimeOfDay,
                          formatDateOnly: _formatDateOnly,
                          dayName: _dayName,
                          onSaved: _load,
                          existingRows: const [],
                          price: priceVal,
                        ),
                      ),
                    );
                  },
                  child: const Text('Continue'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _openBlockEditor(_MergedBlock block) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _GeneratedSlotsPage(
          selectedDate: block.selectedDateForEditor,
          rangeStart: block.rangeStart,
          rangeEnd: block.rangeEnd,
          formatTimeOfDay: _formatTimeOfDay,
          formatDateOnly: _formatDateOnly,
          dayName: _dayName,
          onSaved: _load,
          existingRows: block.childRows,
          price: block.price,
        ),
      ),
    );
  }

  void _onBlockLongPress(_MergedBlock block) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade700,
                  ),
                  title: const Text('Delete this time frame'),
                  subtitle: Text(
                    '${block.rangeLine} · ${block.availableDateStr}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _confirmDeleteEntireBlock(block);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDeleteEntireBlock(_MergedBlock block) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete time frame?',
            style: TextStyle(color: _kPrimaryDark),
          ),
          content: Text(
            'This will remove all ${block.childRows.length} segment'
            '${block.childRows.length == 1 ? '' : 's'} for '
            '${block.availableDateStr} (${block.rangeLine}) from your schedule.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    final ids = block.childRows
        .map((r) => r['id']?.toString())
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .toList();
    if (ids.isEmpty) return;

    try {
      await deleteDoctorAvailabilityByIds(ids);
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Time frame removed.'),
          backgroundColor: _kSuccess,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocks = _mergeSlotsIntoBlocks(_slots);

    return Scaffold(
      backgroundColor: _kSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: _kPrimaryDark),
        title: const Text(
          'Manage Schedule',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: _kPrimaryDark,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSlotDialog,
        icon: const Icon(Icons.add),
        backgroundColor: _kPrimary,
        foregroundColor: Colors.white,
        label: const Text('Add slots between'),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: _kPrimary),
            )
          : _error != null
              ? Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xFFEF4444)),
                  ),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _infoCard(),
                        const SizedBox(height: 20),
                        if (blocks.isEmpty)
                          Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                'No availability yet. Tap “Add slots between” to choose a date and time range, then split it into bookable slots.',
                                style: TextStyle(
                                  color: Color(0xFF64748B),
                                  height: 1.35,
                                ),
                              ),
                            ),
                          )
                        else
                          ...blocks.map((b) => _blockCard(b)),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _infoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6E9F4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _kAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  size: 22,
                  color: _kAccent,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'How it works',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _kPrimaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _infoBullet(
            'Tap “Add slots between” and pick a date, start, and end time for when you are free.',
          ),
          _infoBullet(
            'On the next screen, choose slot length (15, 20, or 30 minutes). Sub-slots use the app theme color; tap or use switches to mark any as unavailable (gray).',
          ),
          _infoBullet(
            'Tap Save slots to publish. This screen groups saved time into one card per continuous block (e.g. 9:00 AM – 10:00 AM).',
          ),
          _infoBullet(
            'Tap a block below to open that range again and fine-tune individual slots. Long-press a block, then tap the delete icon, to remove the whole time frame.',
          ),
          _infoBullet(
            'Past dates and finished time windows are removed automatically when you open this screen. You cannot add a range in the past or that overlaps another range on the same date.',
          ),
        ],
      ),
    );
  }

  Widget _infoBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: _kPrimary, fontSize: 16)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF475569),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blockCard(_MergedBlock block) {
    final dayTitle = _dayName(block.dayOfWeek);
    final dateLine = block.isRecurring
        ? 'Recurring weekly'
        : 'Date: ${block.availableDateStr}';
    final subCount = block.childRows.length;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openBlockEditor(block),
        onLongPress: () => _onBlockLongPress(block),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayTitle,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _kPrimaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dateLine,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: _kPrimary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _kPrimary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        block.rangeLine,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _kPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$subCount bookable segment${subCount == 1 ? '' : 's'} — tap to edit, long-press to delete',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: _kPrimary.withValues(alpha: 0.7),
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Sub-slots review & save ---

class _SlotPiece {
  _SlotPiece({
    required this.start,
    required this.end,
    this.available = true,
    this.dbId,
  });

  DateTime start;
  DateTime end;
  bool available;
  String? dbId;
}

class _GeneratedSlotsPage extends StatefulWidget {
  const _GeneratedSlotsPage({
    required this.selectedDate,
    required this.rangeStart,
    required this.rangeEnd,
    required this.formatTimeOfDay,
    required this.formatDateOnly,
    required this.dayName,
    required this.onSaved,
    required this.existingRows,
    this.price = 0.0,
  });

  final DateTime selectedDate;
  final TimeOfDay rangeStart;
  final TimeOfDay rangeEnd;
  final String Function(TimeOfDay) formatTimeOfDay;
  final String Function(DateTime) formatDateOnly;
  final String Function(int) dayName;
  final Future<void> Function() onSaved;
  /// Empty = new range; non-empty = edit existing DB rows for this window.
  final List<Map<String, dynamic>> existingRows;
  final double price;

  @override
  State<_GeneratedSlotsPage> createState() => _GeneratedSlotsPageState();
}

class _GeneratedSlotsPageState extends State<_GeneratedSlotsPage> {
  int _durationMinutes = 15;
  bool _showAvailableOnly = false;
  List<_SlotPiece> _pieces = [];
  bool _saving = false;
  late final bool _editMode;

  @override
  void initState() {
    super.initState();
    _editMode = widget.existingRows.isNotEmpty;
    if (_editMode) {
      _loadFromExistingRows();
    } else {
      _regeneratePieces();
    }
  }

  DateTime _dayBase() {
    final d = widget.selectedDate;
    return DateTime(d.year, d.month, d.day);
  }

  DateTime _combine(DateTime day, TimeOfDay t) {
    return DateTime(day.year, day.month, day.day, t.hour, t.minute);
  }

  void _loadFromExistingRows() {
    final base = _dayBase();
    final pieces = <_SlotPiece>[];
    for (final r in widget.existingRows) {
      final st = _timeOfDayFrom12h((r['start_time'] ?? '').toString());
      final et = _timeOfDayFrom12h((r['end_time'] ?? '').toString());
      if (st == null || et == null) continue;
      final start = _combine(base, st);
      final end = _combine(base, et);
      pieces.add(
        _SlotPiece(
          start: start,
          end: end,
          available: r['is_available'] == true,
          dbId: r['id']?.toString(),
        ),
      );
    }
    pieces.sort((a, b) => a.start.compareTo(b.start));
    if (pieces.length >= 2) {
      final inferred =
          pieces[1].start.difference(pieces[0].start).inMinutes.abs();
      if (inferred == 15 || inferred == 20 || inferred == 30) {
        _durationMinutes = inferred;
      }
    }
    setState(() => _pieces = pieces);
  }

  void _regeneratePieces() {
    final base = _dayBase();
    final startDt = _combine(base, widget.rangeStart);
    final endDt = _combine(base, widget.rangeEnd);
    final step = Duration(minutes: _durationMinutes);

    final out = <_SlotPiece>[];
    var cursor = startDt;
    while (true) {
      final next = cursor.add(step);
      if (next.isAfter(endDt)) break;
      out.add(_SlotPiece(start: cursor, end: next, available: true));
      cursor = next;
    }
    setState(() => _pieces = out);
  }

  List<_SlotPiece> get _visiblePieces {
    if (!_showAvailableOnly) return _pieces;
    return _pieces.where((p) => p.available).toList();
  }

  Future<void> _saveAll() async {
    if (_pieces.isEmpty) return;

    if (!_pieces.any((p) => p.available)) {
      final deleteFrame = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text(
              'No available slots',
              style: TextStyle(color: _kPrimaryDark),
            ),
            content: const Text(
              'You have not marked any slots as available for this time frame. '
              'To remove it from your schedule, choose Delete time frame. '
              'To keep adjusting slots, choose Go back.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Go back'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete time frame'),
              ),
            ],
          );
        },
      );
      if (!mounted || deleteFrame != true) return;

      if (!_editMode) {
        Navigator.of(context).pop();
        return;
      }

      setState(() => _saving = true);
      try {
        final ids = widget.existingRows
            .map((r) => r['id']?.toString())
            .whereType<String>()
            .where((s) => s.trim().isNotEmpty)
            .toList();
        await deleteDoctorAvailabilityByIds(ids);
        if (!mounted) return;
        Navigator.of(context).pop();
        await widget.onSaved();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Time frame removed from your schedule.'),
            backgroundColor: _kSuccess,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }

    setState(() => _saving = true);
    try {
      final dateStr = widget.formatDateOnly(widget.selectedDate);
      final isRecurring = widget.existingRows.isNotEmpty &&
          (widget.existingRows.first['available_date'] == null ||
              widget.existingRows.first['available_date'].toString().trim().isEmpty);

      if (!_editMode) {
        final cal = DateTime(
          widget.selectedDate.year,
          widget.selectedDate.month,
          widget.selectedDate.day,
        );
        final sm = widget.rangeStart.hour * 60 + widget.rangeStart.minute;
        final em = widget.rangeEnd.hour * 60 + widget.rangeEnd.minute;
        final pastErr = DoctorDataService.validateNewAvailabilityRange(
          calendarDay: cal,
          rangeStartMin: sm,
          rangeEndMinExclusive: em,
        );
        if (pastErr != null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(pastErr)),
            );
          }
          return;
        }
        if (!isRecurring) {
          final overlap =
              await DoctorDataService.findAvailabilityRangeOverlapError(
            availableDateYmd: dateStr,
            rangeStartMin: sm,
            rangeEndMinExclusive: em,
          );
          if (overlap != null) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(overlap)),
              );
            }
            return;
          }
        }
      }

      for (final p in _pieces) {
        final payload = <String, dynamic>{
          'day_of_week': widget.selectedDate.weekday,
          'start_time': widget.formatTimeOfDay(TimeOfDay.fromDateTime(p.start)),
          'end_time': widget.formatTimeOfDay(TimeOfDay.fromDateTime(p.end)),
          'is_available': p.available,
          'price': widget.price,
        };
        if (!isRecurring) {
          payload['available_date'] = dateStr;
        }
        if (p.dbId != null && p.dbId!.isNotEmpty) {
          payload['id'] = p.dbId;
        }
        await DoctorDataService.upsertAvailability(payload);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      await widget.onSaved();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Slots saved successfully.'),
          backgroundColor: _kSuccess,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel =
        '${widget.formatDateOnly(widget.selectedDate)} (${widget.dayName(widget.selectedDate.weekday)})';

    return Scaffold(
      backgroundColor: _kSurface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: _kPrimaryDark),
        title: Text(
          _editMode ? 'Edit slots' : 'Add slots between',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: _kPrimaryDark,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kPrimary,
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _saving || _pieces.isEmpty ? null : _saveAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save slots'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLabel,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
            Text(
              '${widget.formatTimeOfDay(widget.rangeStart)} — ${widget.formatTimeOfDay(widget.rangeEnd)}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 22,
                  color: Color(0xFF64748B),
                ),
                const SizedBox(width: 10),
                Text(
                  _editMode ? 'Slot length (fixed)' : 'Slot length',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                ),
                const Spacer(),
                Text(
                  'Show available only',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
                const SizedBox(width: 6),
                Switch(
                  value: _showAvailableOnly,
                  activeTrackColor: _kPrimary.withValues(alpha: 0.45),
                  thumbColor: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.selected)
                        ? _kPrimary
                        : null,
                  ),
                  onChanged: (v) => setState(() => _showAvailableOnly = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_editMode)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '$_durationMinutes minutes (from your saved slots).',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 15, label: Text('15 min')),
                    ButtonSegment(value: 20, label: Text('20 min')),
                    ButtonSegment(value: 30, label: Text('30 min')),
                  ],
                  selected: {_durationMinutes},
                  onSelectionChanged: (Set<int> next) {
                    setState(() {
                      _durationMinutes = next.first;
                      _regeneratePieces();
                    });
                  },
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: _kPrimary,
                    selectedForegroundColor: Colors.white,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            if (_pieces.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No slots fit in this range for the selected length. Try a longer window or a shorter slot length.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final crossAxisCount = w > 520 ? 4 : (w > 340 ? 3 : 2);
                  final visible = _visiblePieces;
                  if (_showAvailableOnly && visible.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No available slots match this filter.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    );
                  }
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.85,
                    ),
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final p = visible[i];
                      final idx = _pieces.indexOf(p);
                      final label =
                          '${widget.formatTimeOfDay(TimeOfDay.fromDateTime(p.start))}\n–\n${widget.formatTimeOfDay(TimeOfDay.fromDateTime(p.end))}';
                      final bg = p.available
                          ? _kSlotAvailableColor
                          : _kSlotUnavailableColor;
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: idx >= 0
                              ? () => setState(
                                    () => _pieces[idx].available =
                                        !_pieces[idx].available,
                                  )
                              : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    height: 1.15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            const SizedBox(height: 24),
            const Text(
              'Tap a slot or use the list below to mark unavailable (gray).',
              style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
            ),
            const SizedBox(height: 12),
            ..._pieces.asMap().entries.map((e) {
              final i = e.key;
              final p = e.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Switch(
                      value: p.available,
                      activeTrackColor: _kPrimary.withValues(alpha: 0.45),
                      thumbColor: WidgetStateProperty.resolveWith(
                        (s) => s.contains(WidgetState.selected)
                            ? _kPrimary
                            : null,
                      ),
                      onChanged: (v) =>
                          setState(() => _pieces[i].available = v),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: p.available
                              ? _kPrimary.withValues(alpha: 0.12)
                              : _kSlotUnavailableColor.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: p.available
                                ? _kPrimary.withValues(alpha: 0.35)
                                : Colors.grey.shade400,
                          ),
                        ),
                        child: Text(
                          '${widget.formatTimeOfDay(TimeOfDay.fromDateTime(p.start))} – ${widget.formatTimeOfDay(TimeOfDay.fromDateTime(p.end))}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.available
                                ? _kPrimary
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
