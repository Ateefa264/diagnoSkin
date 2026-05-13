import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAppointmentsService {
  AdminAppointmentsService._();

  static final SupabaseClient _client = Supabase.instance.client;

  static Future<List<Map<String, dynamic>>> fetchAppointments() async {
    final res = await _client
        .from('appointments')
        .select()
        .eq('payment_status', 'Pending Payment')
        .order('appointment_date', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  static Future<void> approvePayment(Map<String, dynamic> appointment) async {
    final appointmentId = appointment['id'].toString();
    
    await _client.from('appointments').update({
      'payment_status': 'Approved',
    }).eq('id', appointmentId);

    final patientId = appointment['patient_id'].toString();
    final doctorId = appointment['doctor_id'].toString();
    final patientName = appointment['patient_name'].toString();
    final doctorName = appointment['doctor_name'].toString();

    // Create chat thread
    await _client.from('chat_threads').upsert({
      'patient_id': patientId,
      'doctor_id': doctorId,
      'patient_name': patientName,
      'doctor_name': doctorName,
      'last_message': 'Payment approved. You can now chat.',
      'updated_at': DateTime.now().toIso8601String(),
    }, onConflict: 'patient_id,doctor_id');

    await _client.from('chats').upsert({
      'patient_id': patientId,
      'doctor_id': doctorId,
      'doctor_name': doctorName,
      'name': doctorName,
      'role': 'Doctor',
      'last_message': 'Payment approved. You can now chat.',
      'time': 'Now',
      'updated_at': DateTime.now().toIso8601String(),
    });

  }

  static Future<void> rejectPayment(String appointmentId, String patientId, String doctorName) async {
    await _client.from('appointments').update({
      'payment_status': 'Rejected',
    }).eq('id', appointmentId);
  }
}
