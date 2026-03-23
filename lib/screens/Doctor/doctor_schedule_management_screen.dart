import 'package:flutter/material.dart';
import '../../services/doctor_data_service.dart';

class DoctorScheduleManagementScreen extends StatefulWidget {
  const DoctorScheduleManagementScreen({super.key});

  @override
  State<DoctorScheduleManagementScreen> createState() =>
      _DoctorScheduleManagementScreenState();
}

class _DoctorScheduleManagementScreenState
    extends State<DoctorScheduleManagementScreen> {
  List<Map<String, dynamic>> _slots = [];
  bool _loading = true;
  String? _error;
  bool _savingSlot = false;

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
    const names = ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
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
    bool available = true;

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
              title: const Text('Add Slot'),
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
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: available,
                      onChanged: (v) => setDialogState(() => available = v),
                      title: const Text('Available'),
                      contentPadding: EdgeInsets.zero,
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
                  onPressed: _savingSlot
                      ? null
                      : () async {
                          if (selectedDate == null ||
                              startTime == null ||
                              endTime == null) {
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text('Please select date, start, and end time.'),
                              ),
                            );
                            return;
                          }

                          setState(() => _savingSlot = true);
                          try {
                            await DoctorDataService.upsertAvailability({
                              'day_of_week': selectedDate!.weekday,
                              'available_date': _formatDateOnly(selectedDate!),
                              'start_time': _formatTimeOfDay(startTime!),
                              'end_time': _formatTimeOfDay(endTime!),
                              'is_available': available,
                            });
                            if (!mounted) return;
                            Navigator.pop(dialogContext);
                            await _load();
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              const SnackBar(
                                content: Text('Slot added successfully.'),
                                backgroundColor: Color(0xFF059669),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString()),
                                backgroundColor: const Color(0xFFEF4444),
                              ),
                            );
                          } finally {
                            if (mounted) setState(() => _savingSlot = false);
                          }
                        },
                  child: _savingSlot
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Manage Schedule",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSlotDialog,
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF059669),
        label: const Text('Add Slot'),
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
              : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _infoCard(),
              const SizedBox(height: 20),
              if (_slots.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No schedule slots found. Add slots from backend.'),
                  ),
                )
              else
                ..._slots.map((slot) {
                  return _slotCard(slot);
                }),
            ],
          ),
        ),
      ),
    );
  }

  // ℹ Info Card
  Widget _infoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E7FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: const [
          Icon(Icons.info_outline_rounded, size: 26, color: Color(0xFF4F46E5)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Toggle time slots to make them available or unavailable.",
              style: TextStyle(
                fontSize: 15,
                color: Color(0xFF312E81),
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slotCard(Map<String, dynamic> slot) {
    final available = slot['is_available'] == true;
    final id = slot['id']?.toString() ?? '';
    return Card(
      margin: const EdgeInsets.only(bottom: 18),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _dayName((slot['day_of_week'] ?? 1) as int),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 12),
            if ((slot['available_date'] ?? '').toString().isNotEmpty) ...[
              Text(
                'Date: ${(slot['available_date'] ?? '').toString()}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${slot['start_time'] ?? ''} - ${slot['end_time'] ?? ''}',
                      style: const TextStyle(fontSize: 15, color: Color(0xFF475569)),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Switch(
                  value: available,
                  activeColor: const Color(0xFF059669),
                  onChanged: (val) async {
                    await DoctorDataService.upsertAvailability({
                      'id': id,
                      'day_of_week': slot['day_of_week'],
                      'start_time': slot['start_time'],
                      'end_time': slot['end_time'],
                      'is_available': val,
                    });
                    await _load();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
