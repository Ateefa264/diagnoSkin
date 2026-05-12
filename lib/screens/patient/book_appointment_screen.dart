import 'package:flutter/material.dart';
import '../../services/patient_data_service.dart';
import 'payment_pending_screen.dart';

class BookAppointmentPage extends StatefulWidget {
  const BookAppointmentPage({super.key, this.initialDoctorId});

  /// When set, pre-selects this doctor after the list loads.
  final String? initialDoctorId;

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  List<Map<String, dynamic>> _doctors = [];
  List<Map<String, dynamic>> _availableTimes = [];
  int _selectedDoctor = 0;
  bool _loadingDoctors = true;
  bool _loadingTimes = false;
  int selectedDate = 1;
  int selectedTime = 0;
  String appointmentType = "Video Call";

  late List<String> dates;

  @override
  void initState() {
    super.initState();
    dates = generateDates();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    try {
      final data = await PatientDataService.fetchDoctors();
      if (!mounted) return;
      var index = 0;
      final want = widget.initialDoctorId?.trim();
      if (want != null && want.isNotEmpty) {
        final i = data.indexWhere((d) => d['id'].toString() == want);
        if (i >= 0) index = i;
      }
      setState(() {
        _doctors = data;
        _selectedDoctor = index;
      });
      if (data.isNotEmpty) {
        await _loadAvailableTimes();
      }
    } finally {
      if (mounted) setState(() => _loadingDoctors = false);
    }
  }

  Future<void> _loadAvailableTimes() async {
    if (_doctors.isEmpty) return;
    setState(() => _loadingTimes = true);
    try {
      final chosenDate = DateTime.now().add(Duration(days: selectedDate));
      final times = await PatientDataService.fetchAvailableDoctorSlots(
        doctorId: _doctors[_selectedDoctor]['id'].toString(),
        appointmentDate: chosenDate,
      );
      if (!mounted) return;
      setState(() {
        _availableTimes = times;
        selectedTime = 0;
      });
    } finally {
      if (mounted) setState(() => _loadingTimes = false);
    }
  }

  List<String> generateDates() {
    List<String> d = [];
    DateTime today = DateTime.now();

    for (int i = 0; i < 30; i++) {
      // next 30 days
      DateTime date = today.add(Duration(days: i));
      String day = [
        "Mon",
        "Tue",
        "Wed",
        "Thu",
        "Fri",
        "Sat",
        "Sun",
      ][date.weekday - 1];
      d.add("$day ${date.day}");
    }
    return d;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Book Appointment",
          style: TextStyle(color: Colors.black87),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Doctor Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  child: Icon(Icons.person_rounded),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _loadingDoctors || _doctors.isEmpty
                            ? "Loading doctor..."
                            : ((_doctors[_selectedDoctor]['full_name'] ??
                                        _doctors[_selectedDoctor]['email']) ??
                                    'Doctor')
                                  .toString(),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        _loadingDoctors || _doctors.isEmpty
                            ? ""
                            : (_doctors[_selectedDoctor]['specialization'] ??
                                      'General Doctor')
                                  .toString(),
                        style: TextStyle(color: Colors.grey),
                      ),
                      Row(
                        children: const [
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          SizedBox(width: 4),
                          Text("4.9", style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  "PKR ${(_availableTimes.isNotEmpty && selectedTime < _availableTimes.length) ? _availableTimes[selectedTime]['price'] : '...'}",
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          if (_doctors.isNotEmpty)
            DropdownButtonFormField<int>(
              value: _selectedDoctor,
              decoration: const InputDecoration(
                labelText: 'Select Doctor',
                border: OutlineInputBorder(),
              ),
              items: List.generate(
                _doctors.length,
                (i) => DropdownMenuItem<int>(
                  value: i,
                  child: Text(
                    ((_doctors[i]['full_name'] ?? _doctors[i]['email']) ??
                            'Doctor')
                        .toString(),
                  ),
                ),
              ),
              onChanged: (v) {
                if (v != null) {
                  setState(() => _selectedDoctor = v);
                  _loadAvailableTimes();
                }
              },
            ),
          if (!_loadingDoctors && _doctors.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'No doctors available yet. Ensure doctor account is created and logged in once.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          const SizedBox(height: 16),

          // Select Date
          const Text(
            "Select Date",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 10),

          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dates.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                bool isSelected = i == selectedDate;
                return GestureDetector(
                  onTap: () {
                    setState(() => selectedDate = i);
                    _loadAvailableTimes();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF4A56E2)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        dates[i],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 25),

          // Select Time
          const Text(
            "Select Time",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 10),

          if (_loadingTimes)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_availableTimes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'No free slots for this doctor on selected date.',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _availableTimes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemBuilder: (context, i) {
                bool isSelected = i == selectedTime;
                return GestureDetector(
                  onTap: () => setState(() => selectedTime = i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF4A56E2) : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _availableTimes[i]['time'],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 25),

          // Appointment Type
          // Container(
          //   padding: const EdgeInsets.all(16),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(18),
          //     boxShadow: [
          //       BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 8),
          //     ],
          //   ),
          //   //   child: Column(
          //   //     crossAxisAlignment: CrossAxisAlignment.start,
          //   //     children: [
          //   //       const Text(
          //   //         "Appointment Type",
          //   //         style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          //   //       ),
          //   //       const SizedBox(height: 10),
          //   //       //_radioTile("Video Call"),
          //   //       _radioTile("Chat"),
          //   //     ],
          //   //   ),
          // ),
          //const SizedBox(height: 30),

          // Book Button - show confirmation then return to previous screen
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A56E2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              if (_doctors.isEmpty || _availableTimes.isEmpty) return;
              final chosenDate = DateTime.now().add(
                Duration(days: selectedDate),
              );
              final slot = _availableTimes[selectedTime];
              
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => PaymentPendingScreen(
                    doctorId: _doctors[_selectedDoctor]['id'].toString(),
                    doctorName: (_doctors[_selectedDoctor]['full_name'] ?? _doctors[_selectedDoctor]['email'] ?? 'Doctor').toString(),
                    appointmentDate: chosenDate,
                    appointmentTime: slot['time'],
                    appointmentType: appointmentType,
                    price: (slot['price'] as num).toDouble(),
                  ),
                ),
              );
            },
            child: const Text(
              "Book Appointment",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // Radio Button Widget
  Widget _radioTile(String value) {
    return RadioListTile(
      value: value,
      groupValue: appointmentType,
      title: Text(value),
      activeColor: const Color(0xFF4A56E2),
      onChanged: (v) => setState(() => appointmentType = v!),
    );
  }
}
