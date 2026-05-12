import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'local_skin_scan_storage.dart';

class PatientDataService {
  PatientDataService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static String get _uid => _client.auth.currentUser!.id;
  static String? get currentUserId => _client.auth.currentUser?.id;
  static const String _missingTableCode = 'PGRST205';

  static bool _isMissingTableError(Object error) {
    return error is PostgrestException && error.code == _missingTableCode;
  }

  static Exception _setupRequired(String table) {
    return Exception(
      'Backend table "$table" is missing in Supabase. '
      'Run the SQL setup script first (docs/SUPABASE_BACKEND_SCHEMA.sql).',
    );
  }

  static String _dateOnlyLocal(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a 12-hour time label like `9:00 AM` / `12:30 PM` into 24h components.
  /// Returns `null` if parsing fails.
  static Map<String, int>? _parse12hTimeLabelTo24hParts(String timeLabel) {
    final m = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)',
            caseSensitive: false)
        .firstMatch(timeLabel.trim());
    if (m == null) return null;

    final hour12 = int.tryParse(m.group(1) ?? '');
    final minute = int.tryParse(m.group(2) ?? '');
    final period = (m.group(3) ?? '').toUpperCase();
    if (hour12 == null || minute == null || period.isEmpty) return null;

    final hour24 = period == 'AM' ? (hour12 % 12) : (hour12 % 12) + 12;
    return {'hour': hour24, 'minute': minute};
  }

  static Map<String, DateTime> _appointmentTimeRangeToTimestamps({
    required DateTime baseLocalDate,
    required String appointmentTimeRange,
  }) {
    final parts = appointmentTimeRange.split(' - ');
    if (parts.length != 2) {
      // Fallback for unexpected formatting.
      final fallback = appointmentTimeRange.split(RegExp(r'\s*-\s*'));
      if (fallback.length < 2) {
        throw FormatException('Invalid appointment time range: $appointmentTimeRange');
      }
      return _appointmentTimeRangeToTimestamps(
        baseLocalDate: baseLocalDate,
        appointmentTimeRange: '${fallback[0].trim()} - ${fallback[1].trim()}',
      );
    }

    final startLabel = parts[0].trim();
    final endLabel = parts[1].trim();

    final startParts = _parse12hTimeLabelTo24hParts(startLabel);
    final endParts = _parse12hTimeLabelTo24hParts(endLabel);
    if (startParts == null || endParts == null) {
      throw FormatException('Invalid appointment time labels: $startLabel - $endLabel');
    }

    final startAt = DateTime(
      baseLocalDate.year,
      baseLocalDate.month,
      baseLocalDate.day,
      startParts['hour']!,
      startParts['minute']!,
    );
    final endAt = DateTime(
      baseLocalDate.year,
      baseLocalDate.month,
      baseLocalDate.day,
      endParts['hour']!,
      endParts['minute']!,
    );

    return {'startAt': startAt, 'endAt': endAt};
  }

  static bool _isDoctorRole(dynamic role) {
    return role != null &&
        role.toString().trim().toLowerCase() == 'doctor';
  }

  static String _displayNameFromEmail(String? email) {
    final localPart = (email ?? '').split('@').first.trim();
    if (localPart.isEmpty) return 'Doctor';
    final cleaned = localPart.replaceAll(RegExp(r'[._\-]+'), ' ').trim();
    if (cleaned.isEmpty) return 'Doctor';
    return cleaned
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map(
          (w) =>
              '${w[0].toUpperCase()}${w.length > 1 ? w.substring(1).toLowerCase() : ''}',
        )
        .join(' ');
  }

  static int? _ratingFromRow(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value.toString());
  }

  /// Shapes raw `appointments` rows for the patient UI (dates, rating type).
  static Map<String, dynamic> mapAppointmentRowForPatient(
    Map<String, dynamic> row,
  ) {
    final out = Map<String, dynamic>.from(row);
    final rawDate = row['appointment_date'];
    if (rawDate != null) {
      final dt = DateTime.tryParse(rawDate.toString());
      if (dt != null) {
        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final m = dt.month.toString().padLeft(2, '0');
        final d = dt.day.toString().padLeft(2, '0');
        out['date'] = '${days[dt.weekday - 1]} $d/$m/${dt.year}';
      }
    }
    if (row['appointment_time'] != null) {
      out['time'] = row['appointment_time'];
    }
    if (row['doctor_name'] != null) {
      out['name'] = row['doctor_name'];
    }
    out['rating'] = _ratingFromRow(row['rating']);
    return out;
  }

  static Future<List<Map<String, dynamic>>> fetchAppointments() async {
    try {
      final data = await _client
          .from('appointments')
          .select()
          .eq('patient_id', _uid)
          .order('appointment_date', ascending: false);
      final rows = List<Map<String, dynamic>>.from(data);
      return rows.map(mapAppointmentRowForPatient).toList();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  /// Persists rating on a completed appointment and notifies the doctor.
  static Future<void> submitAppointmentRating({
    required String appointmentId,
    required String doctorId,
    required String patientDisplayName,
    required int rating,
    String? ratingComment,
  }) async {
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'must be between 1 and 5');
    }
    try {
      final payload = <String, dynamic>{
        'rating': rating,
        'updated_at': DateTime.now().toIso8601String(),
      };
      final c = ratingComment?.trim();
      if (c != null && c.isNotEmpty) {
        payload['rating_comment'] = c;
      }
      final updated = await _client
          .from('appointments')
          .update(payload)
          .eq('id', appointmentId)
          .eq('patient_id', _uid)
          .eq('status', 'Completed')
          .select('id')
          .maybeSingle();

      if (updated == null) {
        throw Exception(
          'Could not save rating. The appointment must be completed.',
        );
      }

      if (doctorId.isNotEmpty) {
        try {
          var message =
              '$patientDisplayName rated their consultation $rating out of 5.';
          final note = ratingComment?.trim();
          if (note != null && note.isNotEmpty) {
            final excerpt =
                note.length > 140 ? '${note.substring(0, 140)}…' : note;
            message = '$message “$excerpt”';
          }
          await _client.from('doctor_notifications').insert({
            'doctor_id': doctorId,
            'title': 'New patient rating',
            'message': message,
            'type': 'rating',
            'is_read': false,
            'related_appointment_id': appointmentId,
          });
        } catch (_) {
          // Rating is saved; notification is best-effort.
        }
      }
    } catch (e) {
      if (_isMissingTableError(e)) throw _setupRequired('appointments');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchScanHistory() async {
    try {
      final data = await _client
          .from('scan_history')
          .select()
          .eq('patient_id', _uid)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchJournalEntries() async {
    try {
      final data = await _client
          .from('journal_entries')
          .select()
          .eq('patient_id', _uid)
          .order('entry_date', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> upsertJournalEntry(Map<String, dynamic> payload) async {
    try {
      final sanitized = Map<String, dynamic>.from(payload);
      final dynamic id = sanitized['id'];
      final hasValidId =
          id != null && (!(id is String) || id.trim().isNotEmpty);
      if (!hasValidId) {
        sanitized.remove('id');
        await _client.from('journal_entries').insert(sanitized);
      } else {
        await _client
            .from('journal_entries')
            .update(sanitized..remove('id'))
            .eq('id', id)
            .eq('patient_id', sanitized['patient_id']);
      }
    } catch (e) {
      if (_isMissingTableError(e)) throw _setupRequired('journal_entries');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchReminders() async {
    try {
      final data = await _client
          .from('reminders')
          .select()
          .eq('patient_id', _uid)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> createReminder(Map<String, dynamic> payload) async {
    try {
      await _client.from('reminders').insert(payload);
    } catch (e) {
      if (_isMissingTableError(e)) throw _setupRequired('reminders');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchRecommendations() async {
    try {
      final data = await _client
          .from('recommendations')
          .select()
          .or('patient_id.eq.$_uid,patient_id.is.null')
          .order('priority', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchChatHistory() async {
    try {
      final data = await _client
          .from('ai_chat_history')
          .select()
          .eq('patient_id', _uid)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<Map<String, dynamic>?> fetchPatientProfile() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();
      return data;
    } catch (e) {
      if (_isMissingTableError(e)) return null;
      rethrow;
    }
  }

  static Future<void> upsertPatientProfile(Map<String, dynamic> payload) async {
    try {
      final sanitized = Map<String, dynamic>.from(payload)
        ..removeWhere((key, value) => value == null);
      sanitized['id'] = _uid;
      sanitized['updated_at'] = DateTime.now().toIso8601String();

      await _client.from('profiles').upsert(sanitized, onConflict: 'id');
    } catch (e) {
      if (_isMissingTableError(e)) throw _setupRequired('profiles');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> fetchPatientStats() async {
    final localScanCount = await LocalSkinScanStorage.scanCountForCurrentUser();
    final localHealth =
        await LocalSkinScanStorage.latestCombinedConfidenceForCurrentUser();

    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      return {
        'scanCount': localScanCount,
        'appointmentCount': 0,
        'healthScore': localHealth?.round() ?? 0,
      };
    }

    try {
      final scans = await _client
          .from('scan_history')
          .select('id')
          .eq('patient_id', uid);
      final appointments = await _client
          .from('appointments')
          .select('id')
          .eq('patient_id', uid);
      final latestScan = await _client
          .from('scan_history')
          .select('confidence')
          .eq('patient_id', uid)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final dbScanCount = (scans as List).length;
      final dbConfidence = latestScan?['confidence'];
      final dbHealth = dbConfidence is num
          ? dbConfidence.toDouble()
          : double.tryParse('${dbConfidence ?? 0}') ?? 0;

      final scanCount =
          localScanCount > dbScanCount ? localScanCount : dbScanCount;

      num healthScore = 0;
      if (localHealth != null && localHealth > 0) {
        healthScore = localHealth.round();
      } else if (dbHealth > 0) {
        healthScore = dbHealth.round();
      }

      return {
        'scanCount': scanCount,
        'appointmentCount': (appointments as List).length,
        'healthScore': healthScore,
      };
    } catch (e) {
      if (_isMissingTableError(e)) {
        return {
          'scanCount': localScanCount,
          'appointmentCount': 0,
          'healthScore': localHealth?.round() ?? 0,
        };
      }
      rethrow;
    }
  }

  /// Full public view for a doctor (name, specialization, ratings, reviews).
  /// Uses RPC `get_doctor_public_profile` when deployed (docs/SUPABASE_DOCTOR_PUBLIC_PROFILE.sql);
  /// otherwise reads [profiles] directly (ratings/reviews empty — RLS blocks other patients' rows).
  static Map<String, dynamic>? _doctorPublicProfileFromRpcRaw(dynamic raw) {
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }
    return null;
  }

  static Future<Map<String, dynamic>?> fetchDoctorPublicProfile(
    String doctorId,
  ) async {
    final id = doctorId.trim();
    if (id.isEmpty) return null;

    try {
      final raw = await _client.rpc(
        'get_doctor_public_profile',
        params: {'p_doctor_id': id},
      );
      final map = _doctorPublicProfileFromRpcRaw(raw);
      if (map != null &&
          map['found'] != false &&
          map['profile'] != null) {
        return map;
      }
    } catch (_) {
      // Function missing, wrong signature, or SQL error inside (e.g. missing column).
    }

    return _fetchDoctorPublicProfileFallback(id);
  }

  static Future<Map<String, dynamic>?> _fetchDoctorPublicProfileFallback(
    String doctorId,
  ) async {
    Map<String, dynamic>? buildPayload(Map<String, dynamic> m) {
      if (m.isEmpty) return null;
      final name = (m['full_name'] ?? '').toString().trim();
      if (name.isEmpty) {
        m['full_name'] = _displayNameFromEmail(m['email']?.toString());
      }
      final created = m['created_at'];
      int years = 0;
      final yp = m['years_of_practice'];
      if (yp is int) {
        years = yp;
      } else if (yp != null) {
        years = int.tryParse(yp.toString()) ?? 0;
      }
      if (years <= 0 && created != null) {
        final dt = DateTime.tryParse(created.toString());
        if (dt != null) {
          final now = DateTime.now();
          years = now.year - dt.year;
          if (now.month < dt.month ||
              (now.month == dt.month && now.day < dt.day)) {
            years -= 1;
          }
          if (years < 0) years = 0;
        }
      }
      return {
        'found': true,
        'profile': {
          'id': m['id'],
          'full_name': m['full_name'],
          'specialization': m['specialization'],
          'avatar_url': m['avatar_url'],
          'email': m['email'],
          'phone': m['phone'],
          'years_of_practice': years,
        },
        'average_rating': 0.0,
        'rating_count': 0,
        'reviews': <dynamic>[],
        '_fallback': true,
      };
    }

    try {
      // Do not filter role in SQL (whitespace/case breaks `.eq('role','doctor')`); RLS + app check instead.
      final row = await _client
          .from('profiles')
          .select(
            'id, full_name, specialization, email, phone, avatar_url, created_at, role',
          )
          .eq('id', doctorId)
          .maybeSingle();
      if (row == null) return null;
      final m = Map<String, dynamic>.from(row);
      if (!_isDoctorRole(m['role'])) return null;
      m.remove('role');
      return buildPayload(m);
    } catch (_) {
      try {
        final row = await _client
            .from('profiles')
            .select(
              'id, full_name, specialization, email, phone, created_at, role',
            )
            .eq('id', doctorId)
            .maybeSingle();
        if (row == null) return null;
        final m = Map<String, dynamic>.from(row);
        if (!_isDoctorRole(m['role'])) return null;
        m.remove('role');
        return buildPayload(m);
      } catch (_) {
        return null;
      }
    }
  }

  static Future<List<Map<String, dynamic>>> fetchDoctors() async {
    try {
      final data = await _client
          .from('profiles')
          .select('id, full_name, specialization, email, avatar_url, role')
          .order('full_name');
      final doctors = List<Map<String, dynamic>>.from(data)
          .where((d) => _isDoctorRole(d['role']))
          .map((d) {
            final m = Map<String, dynamic>.from(d);
            m.remove('role');
            return m;
          })
          .toList();
      return doctors.map((d) {
        final fullName = (d['full_name'] ?? '').toString().trim();
        if (fullName.isNotEmpty) return d;
        return {
          ...d,
          'full_name': _displayNameFromEmail(d['email']?.toString()),
        };
      }).toList();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> submitComplaint({
    required String category,
    required String description,
    String? doctorId,
    String? attachmentPath,
  }) async {
    try {
      await _client.from('complaints').insert({
        'complainant_id': _uid,
        'patient_id': _uid,
        'category': category,
        'description': description,
        'doctor_id': doctorId,
        'attachment_path': attachmentPath,
        'status': 'Pending',
      });
    } catch (e) {
      if (_isMissingTableError(e)) throw _setupRequired('complaints');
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

  /// Current user's complaints (newest first), with optional doctor display name.
  static Future<List<Map<String, dynamic>>> fetchMyComplaints() async {
    try {
      final raw = await _client
          .from('complaints')
          .select()
          .eq('complainant_id', _uid)
          .order('created_at', ascending: false);
      final rows = List<Map<String, dynamic>>.from(raw);

      final doctorIds = <String>{};
      for (final r in rows) {
        final did = r['doctor_id']?.toString();
        if (did != null && did.isNotEmpty) doctorIds.add(did);
      }

      Map<String, Map<String, dynamic>> doctorsById = {};
      if (doctorIds.isNotEmpty) {
        final profs = await _client
            .from('profiles')
            .select('id, full_name')
            .inFilter('id', doctorIds.toList());
        for (final p in List<Map<String, dynamic>>.from(profs)) {
          final id = p['id']?.toString();
          if (id != null) doctorsById[id] = p;
        }
      }

      return rows.map((r) {
        final did = r['doctor_id']?.toString();
        final doc = (did != null && did.isNotEmpty) ? doctorsById[did] : null;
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
          'doctorName': doc?['full_name']?.toString(),
          'attachment_path': r['attachment_path']?.toString(),
          'summary': '$category: ${_truncateComplaint(description, 100)}',
        };
      }).toList();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchChats() async {
    try {
      return fetchChatThreads();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> _ensurePatientChatThreadsFromAppointments() async {
    try {
      final rows = await _client
          .from('appointments')
          .select('doctor_id, doctor_name, patient_name')
          .eq('patient_id', _uid)
          .not('doctor_id', 'is', null);
      final data = List<Map<String, dynamic>>.from(rows);
      for (final r in data) {
        final doctorId = r['doctor_id']?.toString();
        if (doctorId == null || doctorId.isEmpty) continue;
        await _client.from('chat_threads').upsert({
          'patient_id': _uid,
          'doctor_id': doctorId,
          'patient_name': (r['patient_name'] ?? '').toString(),
          'doctor_name': (r['doctor_name'] ?? '').toString(),
        }, onConflict: 'patient_id,doctor_id');
      }
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchChatThreads() async {
    try {
      await _ensurePatientChatThreadsFromAppointments();
      final rows = await _client
          .from('chat_threads')
          .select()
          .eq('patient_id', _uid)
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

  static Future<void> sendPatientMessage({
    required String threadId,
    required String message,
  }) async {
    try {
      final text = message.trim();
      if (text.isEmpty) return;
      await _client.from('chat_messages').insert({
        'thread_id': threadId,
        'sender_id': _uid,
        'sender_role': 'patient',
        'message': text,
      });
      await _client.from('chat_threads').update({
        'last_message': text,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', threadId).eq('patient_id', _uid);
    } catch (e) {
      if (_isMissingTableError(e)) return;
      rethrow;
    }
  }

  static Future<void> bookAppointment({
    required String doctorId,
    required DateTime appointmentDate,
    required String appointmentTime,
    required String appointmentType,
    double price = 0.0,
    String paymentStatus = 'Pending Payment',
    String? paymentScreenshotPath,
  }) async {
    try {
      final patientProfile = await _client
          .from('profiles')
          .select('full_name, email')
          .eq('id', _uid)
          .maybeSingle();
      final doctorProfile = await _client
          .from('profiles')
          .select('full_name, specialization')
          .eq('id', doctorId)
          .maybeSingle();

      final patientName = (patientProfile?['full_name'] ?? 'Patient').toString();
      final patientEmail = (patientProfile?['email'] ?? '').toString();
      final doctorName = (doctorProfile?['full_name'] ?? 'Doctor').toString();
      final specialty = (doctorProfile?['specialization'] ?? '').toString();

      final baseLocalDate = DateTime(
        appointmentDate.year,
        appointmentDate.month,
        appointmentDate.day,
      );
      final range = _appointmentTimeRangeToTimestamps(
        baseLocalDate: baseLocalDate,
        appointmentTimeRange: appointmentTime,
      );
      final appointmentStartAt = range['startAt']!;
      final appointmentEndAt = range['endAt']!;

      final inserted = await _client
          .from('appointments')
          .insert({
            'patient_id': _uid,
            'patient_name': patientName,
            'patient_email': patientEmail,
            'doctor_id': doctorId,
            'doctor_name': doctorName,
            'specialty': specialty,
            'appointment_date': baseLocalDate.toIso8601String(),
            'appointment_start_at': appointmentStartAt.toIso8601String(),
            'appointment_end_at': appointmentEndAt.toIso8601String(),
            'appointment_time': appointmentTime,
            'type': appointmentType,
            'status': 'Upcoming',
            'payment_status': paymentStatus,
            'price': price,
            'payment_screenshot_path': paymentScreenshotPath,
          })
          .select('id')
          .maybeSingle();

      final appointmentId = inserted?['id']?.toString();

      if (appointmentId != null && appointmentId.isNotEmpty) {
        await _client.from('doctor_notifications').insert({
          'doctor_id': doctorId,
          'title': 'New Appointment',
          'message':
              '$patientName booked $appointmentType on ${baseLocalDate.toLocal().toString().split(' ').first} at $appointmentTime.',
          'type': 'appointment',
          'related_appointment_id': appointmentId,
        });
      }

      // Only create chat thread immediately if payment is approved (or bypass).
      if (paymentStatus == 'Approved') {
        await _client.from('chat_threads').upsert({
          'patient_id': _uid,
          'doctor_id': doctorId,
          'patient_name': patientName,
          'doctor_name': doctorName,
          'last_message': 'Appointment booked',
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'patient_id,doctor_id');

        await _client.from('chats').upsert({
          'patient_id': _uid,
          'doctor_id': doctorId,
          'doctor_name': doctorName,
          'name': doctorName,
          'role': 'Doctor',
          'last_message': 'Appointment booked',
          'time': 'Now',
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      if (_isMissingTableError(e)) throw _setupRequired('appointments');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchAvailableDoctorSlots({
    required String doctorId,
    required DateTime appointmentDate,
  }) async {
    try {
      final dayOfWeek = appointmentDate.weekday;
      final dateOnly = _dateOnlyLocal(appointmentDate);

      final recurringAvailabilityRows = await _client
          .from('doctor_availability')
          .select('start_time, end_time, is_available, price')
          .eq('doctor_id', doctorId)
          .eq('day_of_week', dayOfWeek)
          .isFilter('available_date', null)
          .eq('is_available', true)
          .order('start_time');

      final dateSpecificAvailabilityRows = await _client
          .from('doctor_availability')
          .select('start_time, end_time, is_available, price')
          .eq('doctor_id', doctorId)
          .eq('available_date', dateOnly)
          .eq('is_available', true)
          .order('start_time');

      final bookedRows = await _client
          .from('appointments')
          .select('appointment_time')
          .eq('doctor_id', doctorId)
          .gte(
            'appointment_date',
            DateTime(
              appointmentDate.year,
              appointmentDate.month,
              appointmentDate.day,
            ).toIso8601String(),
          )
          .lt(
            'appointment_date',
            DateTime(
              appointmentDate.year,
              appointmentDate.month,
              appointmentDate.day + 1,
            ).toIso8601String(),
          )
          .neq('status', 'Cancelled');

      final booked = bookedRows
          .map((e) => (e['appointment_time'] ?? '').toString())
          .where((e) => e.isNotEmpty)
          .toSet();

      final allRows = [
        ...dateSpecificAvailabilityRows,
        ...recurringAvailabilityRows,
      ];

      final Map<String, double> priceMap = {};
      final allSlots = allRows.map((e) {
        final slot = '${(e['start_time'] ?? '').toString()} - ${(e['end_time'] ?? '').toString()}';
        priceMap[slot] = double.tryParse(e['price']?.toString() ?? '0') ?? 0.0;
        return slot;
      }).where((e) => !e.startsWith(' - ')).toSet().toList()..sort();

      return allSlots
          .where((slot) => !booked.contains(slot))
          .map((slot) => {'time': slot, 'price': priceMap[slot] ?? 0.0})
          .toList();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }
}
