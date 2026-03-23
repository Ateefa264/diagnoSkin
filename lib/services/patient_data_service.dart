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

  static Future<List<Map<String, dynamic>>> fetchAppointments() async {
    try {
      final data = await _client
          .from('appointments')
          .select()
          .eq('patient_id', _uid)
          .order('appointment_date', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      if (_isMissingTableError(e)) return [];
      rethrow;
    }
  }

  static Future<void> submitAppointmentRating({
    required dynamic appointmentId,
    required int rating,
  }) async {
    try {
      await _client
          .from('appointments')
          .update({'rating': rating})
          .eq('id', appointmentId)
          .eq('patient_id', _uid);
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

  static Future<List<Map<String, dynamic>>> fetchDoctors() async {
    try {
      final data = await _client
          .from('profiles')
          .select('id, full_name, specialization, email')
          .eq('role', 'doctor')
          .order('full_name');
      final doctors = List<Map<String, dynamic>>.from(data);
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
