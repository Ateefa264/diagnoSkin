import 'package:flutter/material.dart';
import '../../services/doctor_data_service.dart';
import '../../utils/responsive.dart';
import 'doctor_filed_complaint_detail_screen.dart';

/// Complaints submitted by the current doctor (about patients).
class DoctorMyFiledComplaintsScreen extends StatefulWidget {
  const DoctorMyFiledComplaintsScreen({super.key});

  @override
  State<DoctorMyFiledComplaintsScreen> createState() =>
      _DoctorMyFiledComplaintsScreenState();
}

class _DoctorMyFiledComplaintsScreenState
    extends State<DoctorMyFiledComplaintsScreen> {
  List<Map<String, dynamic>> _items = [];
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
      final list = await DoctorDataService.fetchMyFiledComplaints();
      if (!mounted) return;
      setState(() {
        _items = list;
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
    double rw(double v) => responsive.fromWidth(v);
    double rh(double v) => responsive.fromHeight(v);
    double rs(double v) => responsive.fromShortest(v);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'My complaints',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _load,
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
                    Text(_error!, textAlign: TextAlign.center),
                    SizedBox(height: rh(16)),
                    FilledButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              ),
            )
          : _items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_rounded,
                    size: rs(56),
                    color: const Color(0xFF718096),
                  ),
                  SizedBox(height: rh(12)),
                  Text(
                    'No complaints yet',
                    style: TextStyle(
                      fontSize: rs(16),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: EdgeInsets.all(rw(16)),
                itemCount: _items.length,
                itemBuilder: (context, i) {
                  final c = _items[i];
                  final resolved = c['status'] == 'Resolved';
                  final color = resolved
                      ? const Color(0xFF059669)
                      : const Color(0xFFD97706);
                  final patient = c['patientName']?.toString().trim().isNotEmpty ==
                          true
                      ? c['patientName'].toString()
                      : 'Patient';
                  return Card(
                    margin: EdgeInsets.only(bottom: rh(12)),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(rs(12)),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.all(rw(12)),
                      title: Text(
                        c['summary']?.toString() ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: rs(14),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Padding(
                        padding: EdgeInsets.only(top: rh(8)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Patient: $patient',
                              style: TextStyle(
                                fontSize: rs(12),
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            SizedBox(height: rh(6)),
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: rw(8),
                                    vertical: rh(4),
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(rs(8)),
                                  ),
                                  child: Text(
                                    c['status']?.toString() ?? '',
                                    style: TextStyle(
                                      fontSize: rs(11),
                                      color: color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                SizedBox(width: rw(8)),
                                Text(
                                  c['date']?.toString() ?? '',
                                  style: TextStyle(
                                    fontSize: rs(12),
                                    color: const Color(0xFF718096),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        size: rs(22),
                        color: const Color(0xFF718096),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DoctorFiledComplaintDetailScreen(
                              complaint: Map<String, dynamic>.from(c),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
    );
  }
}
