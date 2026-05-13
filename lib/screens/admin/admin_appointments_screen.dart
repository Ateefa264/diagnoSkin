import 'package:flutter/material.dart';
import '../../services/admin_appointments_service.dart';
import '../../utils/responsive.dart';
import 'admin_appointment_detail_screen.dart';

class AdminAppointmentsScreen extends StatefulWidget {
  const AdminAppointmentsScreen({super.key});

  @override
  State<AdminAppointmentsScreen> createState() => _AdminAppointmentsScreenState();
}

class _AdminAppointmentsScreenState extends State<AdminAppointmentsScreen> {
  List<Map<String, dynamic>> _appointments = [];
  bool _loading = true;
  String? _error;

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
      final list = await AdminAppointmentsService.fetchAppointments();
      if (!mounted) return;
      setState(() {
        _appointments = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'Appointments Management',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: EdgeInsets.all(rw(24)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      size: rs(48),
                      color: const Color(0xFFEF4444),
                    ),
                    SizedBox(height: rh(16)),
                    Text(
                      'Could not load appointments',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(16),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2C3E50),
                      ),
                    ),
                    SizedBox(height: rh(8)),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: rs(12),
                        color: const Color(0xFF718096),
                      ),
                    ),
                    SizedBox(height: rh(20)),
                    FilledButton(
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : _appointments.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    size: rs(64),
                    color: const Color(0xFF718096),
                  ),
                  SizedBox(height: rh(16)),
                  Text(
                     'No appointments',
                    style: TextStyle(
                      fontSize: rs(18),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(rw(16)),
                itemCount: _appointments.length,
                itemBuilder: (context, index) {
                  final appointment = _appointments[index];
                  return _buildAppointmentCard(
                    context,
                    responsive,
                    appointment: appointment,
                    onViewDetails: () async {
                      final changed = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AdminAppointmentDetailScreen(
                            appointment: appointment,
                          ),
                        ),
                      );
                      if (changed == true && mounted) _load();
                    },
                  );
                },
              ),
            ),
    );
  }

  Widget _buildAppointmentCard(
    BuildContext context,
    Responsive responsive, {
    required Map<String, dynamic> appointment,
    required VoidCallback onViewDetails,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    final paymentStatus = appointment['payment_status']?.toString() ?? 'Pending Payment';
    final isPending = paymentStatus == 'Pending Payment';
    final statusColor = isPending
        ? const Color(0xFFD97706)
        : paymentStatus == 'Approved'
            ? const Color(0xFF059669)
            : const Color(0xFFEF4444);

    return Card(
      margin: EdgeInsets.only(bottom: rh(12)),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rs(12)),
        side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(rw(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(rw(8)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E7FF),
                    borderRadius: BorderRadius.circular(rs(8)),
                  ),
                  child: Icon(
                    Icons.event_note_rounded,
                    size: rs(20),
                    color: const Color(0xFF3B82F6),
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment['patient_name']?.toString() ?? 'Patient',
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: rh(4)),
                      Text(
                        'With: ${appointment['doctor_name']?.toString() ?? 'Doctor'}',
                        style: TextStyle(
                          fontSize: rs(13),
                          color: const Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: rw(10),
                    vertical: rh(4),
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(rs(12)),
                  ),
                  child: Text(
                    paymentStatus,
                    style: TextStyle(
                      fontSize: rs(12),
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(12)),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            SizedBox(height: rh(12)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: rw(12),
                    runSpacing: rh(4),
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: rs(14),
                            color: const Color(0xFF718096),
                          ),
                          SizedBox(width: rw(6)),
                          Text(
                            (appointment['appointment_date']?.toString() ?? '').split('T').first,
                            style: TextStyle(
                              fontSize: rs(12),
                              color: const Color(0xFF718096),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: rs(14),
                            color: const Color(0xFF718096),
                          ),
                          SizedBox(width: rw(6)),
                          Flexible(
                            child: Text(
                              appointment['appointment_time']?.toString() ?? '',
                              style: TextStyle(
                                fontSize: rs(12),
                                color: const Color(0xFF718096),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onViewDetails,
                  child: Text(
                    'View Details',
                    style: TextStyle(
                      fontSize: rs(14),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF3B82F6),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
