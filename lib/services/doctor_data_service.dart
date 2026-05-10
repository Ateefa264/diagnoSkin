import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorDataService {
  DoctorDataService._();

  static final SupabaseClient _client = Supabase.instance.client;
  static const String _missingTableCode = 'PGRST205';

  static String get _uid => _client.auth.currentUser!.id;

  static bool _isMissingTableError(Object error) {
    return error is PostgrestException && error.code == _missingTableCode;
  }

  static Future<Map<String, dynamic>?> fetchDoctorProfile() async {
    try {
      return await _client.from('profiles').select().eq('id', _uid).maybeSingle();
    } catch (e) {
      if (_isMissingTableError(e)) return null;
      rethrow;
    }
  }

  static Future<void> upsertDoctorProfile(Map<String, dynamic> payload) async {
    try {
      final sanitized = Map<String, dynamic>.from(payload)
        ..removeWhere((key, value) => value == null);
      sanitized['id'] = _uid;
      sanitized['role'] = 'doctor';
      sanitized['updated_at'] = DateTime.now().toIso8601String();
      await _client.from('profiles').upsert(sanitized, onConflict: 'id');
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchDoctorAppointments() async {
    try {
      final rows = await _client
          .from('appointments')
          .select()
          .eq('doctor_id', _uid)
          .order('appointment_date', ascending: true);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> updateAppointmentStatus({
    required String appointmentId,
    required String status,
  }) async {
    try {
      await _client
          .from('appointments')
          .update({'status': status, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', appointmentId)
          .eq('doctor_id', _uid);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> fetchDashboardData() async {
    final profile = await fetchDoctorProfile();
    final appointments = await fetchDoctorAppointments();
    final notifications = await fetchNotifications();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    final todayAppointments = appointments.where((a) {
      final raw = a['appointment_date'];
      if (raw == null) return false;
      final dt = DateTime.tryParse(raw.toString());
      if (dt == null) return false;
      return dt.isAfter(today.subtract(const Duration(milliseconds: 1))) &&
          dt.isBefore(tomorrow);
    }).toList();

    final completed = appointments.where((a) => a['status'] == 'Completed').length;
    final upcoming = appointments.where((a) => a['status'] == 'Upcoming').length;

    return {
      'profile': profile,
      'appointments': appointments,
      'todayAppointments': todayAppointments,
      'stats': {
        'totalAppointments': appointments.length,
        'upcomingAppointments': upcoming,
        'completedAppointments': completed,
        'averageRating': _computeAverageRating(appointments),
        'unreadNotifications': notifications.where((n) => n['is_read'] != true).length,
      },
    };
  }

  static double _computeAverageRating(List<Map<String, dynamic>> appointments) {
    final ratings = appointments
        .map((a) => a['rating'])
        .where((r) => r is num)
        .cast<num>()
        .toList();
    if (ratings.isEmpty) return 0;
    final sum = ratings.fold<num>(0, (p, e) => p + e);
    return sum / ratings.length;
  }

  static Future<List<Map<String, dynamic>>> fetchAvailability() async {
    try {
      final rows = await _client
          .from('doctor_availability')
          .select()
          .eq('doctor_id', _uid)
          .order('day_of_week')
          .order('start_time');
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  /// Parses labels like `9:45 AM` / `12:30 PM` to minutes from midnight.
  static int? parse12hTimeToMinutes(String label) {
    final m = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)',
      caseSensitive: false,
    ).firstMatch(label.trim());
    if (m == null) return null;
    final h12 = int.tryParse(m.group(1) ?? '') ?? 0;
    final min = int.tryParse(m.group(2) ?? '') ?? 0;
    final ap = (m.group(3) ?? '').toUpperCase();
    final h24 = ap == 'AM'
        ? (h12 == 12 ? 0 : h12)
        : (h12 == 12 ? 12 : h12 + 12);
    return h24 * 60 + min;
  }

  /// Half-open intervals [start, end) in minutes.
  static bool minutesRangesOverlap(
    int startA,
    int endAExclusive,
    int startB,
    int endBExclusive,
  ) {
    return startA < endBExclusive && startB < endAExclusive;
  }

  static String formatMinutesAs12hLabel(int totalMinutes) {
    var h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    final period = h >= 12 ? 'PM' : 'AM';
    var h12 = h % 12;
    if (h12 == 0) h12 = 12;
    final mm = m.toString().padLeft(2, '0');
    return '$h12:$mm $period';
  }

  /// Returns null if OK, else a user-facing error.
  /// [rangeStartMin] / [rangeEndMinExclusive] are minutes from midnight (half-open).
  static String? validateNewAvailabilityRange({
    required DateTime calendarDay,
    required int rangeStartMin,
    required int rangeEndMinExclusive,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(calendarDay.year, calendarDay.month, calendarDay.day);
    if (d.isBefore(today)) {
      return 'Cannot add availability on a past date.';
    }
    final sm = rangeStartMin;
    final em = rangeEndMinExclusive;
    if (em <= sm) {
      return 'End time must be after start time.';
    }
    if (d == today) {
      final nowMin = now.hour * 60 + now.minute;
      if (sm < nowMin) {
        return 'Start time must be at or after the current time '
            '(${formatMinutesAs12hLabel(nowMin)}).';
      }
      if (em <= nowMin) {
        return 'End time must be after the current time.';
      }
    }
    return null;
  }

  /// Rows with [available_date] set whose calendar day is before today, or
  /// today but end time is not after now, are deleted. Recurring (null date)
  /// rows are left unchanged.
  static Future<int> deletePastAvailabilityRows() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return 0;
    List<Map<String, dynamic>> rows;
    try {
      rows = await _client
          .from('doctor_availability')
          .select()
          .eq('doctor_id', uid);
    } catch (e) {
      if (_isMissingTableError(e)) return 0;
      rethrow;
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nowMin = now.hour * 60 + now.minute;
    final ids = <String>[];
    for (final r in List<Map<String, dynamic>>.from(rows)) {
      final ad = (r['available_date'] ?? '').toString().trim();
      if (ad.isEmpty) continue;
      final dt = DateTime.tryParse(ad);
      if (dt == null) continue;
      final dayOnly = DateTime(dt.year, dt.month, dt.day);
      final id = r['id']?.toString();
      if (id == null || id.isEmpty) continue;

      if (dayOnly.isBefore(today)) {
        ids.add(id);
        continue;
      }
      if (dayOnly == today) {
        final endM = parse12hTimeToMinutes(r['end_time']?.toString() ?? '');
        if (endM != null && endM <= nowMin) {
          ids.add(id);
        }
      }
    }
    for (final id in ids) {
      try {
        await _client
            .from('doctor_availability')
            .delete()
            .eq('id', id)
            .eq('doctor_id', uid);
      } catch (_) {}
    }
    return ids.length;
  }

  /// Half-open [rangeStartMin, rangeEndMinExclusive) vs existing rows that day.
  /// [excludeRowIds]: rows to ignore (e.g. being edited).
  static Future<String?> findAvailabilityRangeOverlapError({
    required String availableDateYmd,
    required int rangeStartMin,
    required int rangeEndMinExclusive,
    Set<String> excludeRowIds = const {},
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    if (rangeEndMinExclusive <= rangeStartMin) return null;

    List<Map<String, dynamic>> rows;
    try {
      final data = await _client
          .from('doctor_availability')
          .select()
          .eq('doctor_id', uid)
          .eq('available_date', availableDateYmd);
      rows = List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return null;
      rethrow;
    }

    var maxConflictEnd = -1;
    for (final r in rows) {
      final id = r['id']?.toString() ?? '';
      if (id.isEmpty || excludeRowIds.contains(id)) continue;
      final rs = parse12hTimeToMinutes(r['start_time']?.toString() ?? '');
      final re = parse12hTimeToMinutes(r['end_time']?.toString() ?? '');
      if (rs == null || re == null) continue;
      if (minutesRangesOverlap(
            rangeStartMin,
            rangeEndMinExclusive,
            rs,
            re,
          ) &&
          re > maxConflictEnd) {
        maxConflictEnd = re;
      }
    }
    if (maxConflictEnd < 0) return null;

    final suggest = formatMinutesAs12hLabel(maxConflictEnd);
    return 'This time overlaps existing availability on that date. '
        'Choose a range that does not intersect existing slots '
        '(for example, start at or after $suggest).';
  }

  static Future<void> upsertAvailability(Map<String, dynamic> payload) async {
    try {
      final sanitized = Map<String, dynamic>.from(payload)
        ..removeWhere((key, value) => value == null);
      sanitized['doctor_id'] = _uid;
      sanitized['updated_at'] = DateTime.now().toIso8601String();
      final id = sanitized['id'];
      if (id == null || (id is String && id.trim().isEmpty)) {
        sanitized.remove('id');
        await _client.from('doctor_availability').insert(sanitized);
      } else {
        await _client
            .from('doctor_availability')
            .update(sanitized..remove('id'))
            .eq('id', id)
            .eq('doctor_id', _uid);
      }
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchNotifications() async {
    try {
      final rows = await _client
          .from('doctor_notifications')
          .select()
          .eq('doctor_id', _uid)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> markNotificationRead(String id) async {
    try {
      await _client
          .from('doctor_notifications')
          .update({'is_read': true})
          .eq('id', id)
          .eq('doctor_id', _uid);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<void> markAllNotificationsRead() async {
    try {
      await _client
          .from('doctor_notifications')
          .update({'is_read': true})
          .eq('doctor_id', _uid)
          .eq('is_read', false);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchChatThreads() async {
    try {
      await _ensureDoctorChatThreadsFromAppointments();
      final rows = await _client
          .from('chat_threads')
          .select()
          .eq('doctor_id', _uid)
          .order('updated_at', ascending: false);
      final threads = List<Map<String, dynamic>>.from(rows);
      if (threads.isEmpty) return threads;

      final threadIds = threads
          .map((e) => e['id']?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
      if (threadIds.isEmpty) return threads;

      final messageRows = await _client
          .from('chat_messages')
          .select('thread_id, created_at')
          .inFilter('thread_id', threadIds)
          .order('created_at', ascending: false);

      final latestByThread = <String, String>{};
      for (final m in List<Map<String, dynamic>>.from(messageRows)) {
        final tid = m['thread_id']?.toString() ?? '';
        final createdAt = m['created_at']?.toString() ?? '';
        if (tid.isEmpty || createdAt.isEmpty) continue;
        latestByThread.putIfAbsent(tid, () => createdAt);
      }

      final enriched = threads.map((t) {
        final id = t['id']?.toString() ?? '';
        final latest = latestByThread[id];
        if (latest == null) return t;
        return {...t, 'last_message_at': latest};
      }).toList();

      enriched.sort((a, b) {
        final aRaw = (a['last_message_at'] ?? a['updated_at'] ?? '').toString();
        final bRaw = (b['last_message_at'] ?? b['updated_at'] ?? '').toString();
        final aDt = DateTime.tryParse(aRaw);
        final bDt = DateTime.tryParse(bRaw);
        if (aDt == null && bDt == null) return 0;
        if (aDt == null) return 1;
        if (bDt == null) return -1;
        return bDt.compareTo(aDt);
      });

      return enriched;
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> _ensureDoctorChatThreadsFromAppointments() async {
    try {
      final rows = await _client
          .from('appointments')
          .select('patient_id, patient_name, doctor_name')
          .eq('doctor_id', _uid)
          .not('patient_id', 'is', null);
      final data = List<Map<String, dynamic>>.from(rows);
      for (final r in data) {
        final patientId = r['patient_id']?.toString();
        if (patientId == null || patientId.isEmpty) continue;
        await _client.from('chat_threads').upsert({
          'patient_id': patientId,
          'doctor_id': _uid,
          'patient_name': (r['patient_name'] ?? '').toString(),
          'doctor_name': (r['doctor_name'] ?? '').toString(),
        }, onConflict: 'patient_id,doctor_id');
      }
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchChatMessages(String threadId) async {
    try {
      final rows = await _client
          .from('chat_messages')
          .select()
          .eq('thread_id', threadId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static String _formatComplaintDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final m = dt.month.toString().padLeft(2, '0');
      final d = dt.day.toString().padLeft(2, '0');
      return '${dt.year}-$m-$d';
    } catch (_) {
      return iso;
    }
  }

  static String _truncateComplaint(String text, int max) {
    final t = text.trim();
    if (t.length <= max) return t;
    return '${t.substring(0, max)}…';
  }

  /// Patients who have at least one appointment with this doctor (for complaint picker).
  static Future<List<Map<String, dynamic>>> fetchPatientsForComplaintPicker() async {
    try {
      final appointments = await fetchDoctorAppointments();
      final patientIds = <String>{};
      for (final a in appointments) {
        final pid = a['patient_id']?.toString();
        if (pid != null && pid.isNotEmpty) patientIds.add(pid);
      }
      if (patientIds.isEmpty) return [];

      final profs = await _client
          .from('profiles')
          .select('id, full_name, email')
          .inFilter('id', patientIds.toList());
      final byId = <String, Map<String, dynamic>>{};
      for (final p in List<Map<String, dynamic>>.from(profs)) {
        final id = p['id']?.toString();
        if (id != null) byId[id] = p;
      }

      final list = patientIds.map((id) {
        final p = byId[id];
        final name = p?['full_name']?.toString().trim();
        final display = (name != null && name.isNotEmpty)
            ? name
            : (p?['email']?.toString().split('@').first ?? 'Patient');
        return {'id': id, 'full_name': display};
      }).toList()
        ..sort((a, b) => (a['full_name'] as String).toLowerCase().compareTo(
              (b['full_name'] as String).toLowerCase(),
            ));
      return list;
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  /// Complaints filed by the current doctor about a patient (newest first).
  static Future<List<Map<String, dynamic>>> fetchMyFiledComplaints() async {
    try {
      final raw = await _client
          .from('complaints')
          .select()
          .eq('complainant_id', _uid)
          .order('created_at', ascending: false);
      final rows = List<Map<String, dynamic>>.from(raw);

      final patientIds = <String>{};
      for (final r in rows) {
        final pid = r['patient_id']?.toString();
        if (pid != null && pid.isNotEmpty) patientIds.add(pid);
      }

      Map<String, Map<String, dynamic>> patientsById = {};
      if (patientIds.isNotEmpty) {
        final profs = await _client
            .from('profiles')
            .select('id, full_name')
            .inFilter('id', patientIds.toList());
        for (final p in List<Map<String, dynamic>>.from(profs)) {
          final id = p['id']?.toString();
          if (id != null) patientsById[id] = p;
        }
      }

      return rows.map((r) {
        final pid = r['patient_id']?.toString();
        final patient =
            (pid != null && pid.isNotEmpty) ? patientsById[pid] : null;
        final category = r['category']?.toString() ?? '';
        final description = r['description']?.toString() ?? '';
        final created = r['created_at']?.toString();
        return {
          'id': r['id']?.toString(),
          'category': category,
          'description': description,
          'status': r['status']?.toString() ?? 'Pending',
          'created_at': created,
          'date': _formatComplaintDate(created),
          'patientName': patient?['full_name']?.toString(),
          'attachment_path': r['attachment_path']?.toString(),
          'summary': '$category: ${_truncateComplaint(description, 100)}',
          'filedByDoctor': true,
        };
      }).toList();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> submitComplaintAgainstPatient({
    required String patientId,
    required String category,
    required String description,
    String? attachmentPath,
  }) async {
    try {
      await _client.from('complaints').insert({
        'complainant_id': _uid,
        'patient_id': patientId,
        'doctor_id': _uid,
        'category': category,
        'description': description,
        'attachment_path': attachmentPath,
        'status': 'Pending',
      });
    } catch (e) {
      if (_isMissingTableError(e)) {
        throw Exception(
          'Complaints need the complainant_id migration. Run docs/SUPABASE_DOCTOR_FILE_COMPLAINTS.sql in Supabase.',
        );
      }
      rethrow;
    }
  }

  /// Complaints filed against the current doctor (newest first).
  static Future<List<Map<String, dynamic>>> fetchComplaintsAboutMe() async {
    try {
      final raw = await _client
          .from('complaints')
          .select()
          .eq('doctor_id', _uid)
          .order('created_at', ascending: false);
      final rows = List<Map<String, dynamic>>.from(raw);

      final patientIds = <String>{};
      for (final r in rows) {
        final pid = r['patient_id']?.toString();
        if (pid != null && pid.isNotEmpty) patientIds.add(pid);
      }

      Map<String, Map<String, dynamic>> patientsById = {};
      if (patientIds.isNotEmpty) {
        final profs = await _client
            .from('profiles')
            .select('id, full_name')
            .inFilter('id', patientIds.toList());
        for (final p in List<Map<String, dynamic>>.from(profs)) {
          final id = p['id']?.toString();
          if (id != null) patientsById[id] = p;
        }
      }

      return rows.map((r) {
        final pid = r['patient_id']?.toString();
        final patient =
            (pid != null && pid.isNotEmpty) ? patientsById[pid] : null;
        final category = r['category']?.toString() ?? '';
        final description = r['description']?.toString() ?? '';
        final created = r['created_at']?.toString();
        return {
          'id': r['id']?.toString(),
          'category': category,
          'description': description,
          'status': r['status']?.toString() ?? 'Pending',
          'created_at': created,
          'date': _formatComplaintDate(created),
          'patientName': patient?['full_name']?.toString(),
          'attachment_path': r['attachment_path']?.toString(),
          'summary': '$category: ${_truncateComplaint(description, 100)}',
        };
      }).toList();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> sendDoctorMessage({
    required String threadId,
    required String message,
  }) async {
    try {
      await _client.from('chat_messages').insert({
        'thread_id': threadId,
        'sender_id': _uid,
        'sender_role': 'doctor',
        'message': message.trim(),
      });
      await _client.from('chat_threads').update({
        'last_message': message.trim(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', threadId).eq('doctor_id', _uid);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }
}

/// Deletes [doctor_availability] rows for the signed-in doctor.
///
/// Kept as a library top-level function (not a static on [DoctorDataService])
/// so schedule flows do not hit misleading `NoSuchMethodError` static dispatch
/// issues seen on some hot-reload / device builds.
Future<void> deleteDoctorAvailabilityByIds(List<String> ids) async {
  final client = Supabase.instance.client;
  final uid = client.auth.currentUser?.id;
  if (uid == null || ids.isEmpty) return;
  for (final raw in ids) {
    final id = raw.trim();
    if (id.isEmpty) continue;
    try {
      await client
          .from('doctor_availability')
          .delete()
          .eq('id', id)
          .eq('doctor_id', uid);
    } catch (_) {}
  }
}
