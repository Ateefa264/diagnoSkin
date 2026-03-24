import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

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
    try {
      final data = await _client
          .from('profiles')
          .select()
          .eq('id', _uid)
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
    try {
      final scans = await _client
          .from('scan_history')
          .select('id')
          .eq('patient_id', _uid);
      final appointments = await _client
          .from('appointments')
          .select('id')
          .eq('patient_id', _uid);
      final latestScan = await _client
          .from('scan_history')
          .select('confidence')
          .eq('patient_id', _uid)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      return {
        'scanCount': (scans as List).length,
        'appointmentCount': (appointments as List).length,
        'healthScore': latestScan?['confidence'] ?? 0,
      };
    } catch (e) {
      if (_isMissingTableError(e)) {
        return {'scanCount': 0, 'appointmentCount': 0, 'healthScore': 0};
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
      final data = await _client
          .from('chats')
          .select()
          .eq('patient_id', _uid)
          .order('updated_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> bookAppointment({
    required String doctorId,
    required DateTime appointmentDate,
    required String appointmentTime,
    required String appointmentType,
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

      final inserted = await _client
          .from('appointments')
          .insert({
            'patient_id': _uid,
            'patient_name': patientName,
            'patient_email': patientEmail,
            'doctor_id': doctorId,
            'doctor_name': doctorName,
            'specialty': specialty,
            'appointment_date': appointmentDate.toIso8601String(),
            'appointment_time': appointmentTime,
            'type': appointmentType,
            'status': 'Upcoming',
          })
          .select('id')
          .maybeSingle();

      final appointmentId = inserted?['id']?.toString();

      if (appointmentId != null && appointmentId.isNotEmpty) {
        await _client.from('doctor_notifications').insert({
          'doctor_id': doctorId,
          'title': 'New Appointment',
          'message':
              '$patientName booked $appointmentType on ${appointmentDate.toLocal().toString().split(' ').first} at $appointmentTime.',
          'type': 'appointment',
          'related_appointment_id': appointmentId,
        });
      }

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
    } catch (e) {
      if (_isMissingTableError(e)) throw _setupRequired('appointments');
      rethrow;
    }
  }

  static Future<List<String>> fetchAvailableDoctorSlots({
    required String doctorId,
    required DateTime appointmentDate,
  }) async {
    try {
      final dayOfWeek = appointmentDate.weekday;
      final dateOnly = _dateOnlyLocal(appointmentDate);

      final recurringAvailabilityRows = await _client
          .from('doctor_availability')
          .select('start_time, end_time, is_available')
          .eq('doctor_id', doctorId)
          .eq('day_of_week', dayOfWeek)
          .isFilter('available_date', null)
          .eq('is_available', true)
          .order('start_time');

      final dateSpecificAvailabilityRows = await _client
          .from('doctor_availability')
          .select('start_time, end_time, is_available')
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

      final allSlots = allRows
          .map(
            (e) =>
                '${(e['start_time'] ?? '').toString()} - ${(e['end_time'] ?? '').toString()}',
          )
          .where((e) => !e.startsWith(' - '))
          .toSet()
          .toList()
        ..sort();

      return allSlots.where((slot) => !booked.contains(slot)).toList();
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }
}
