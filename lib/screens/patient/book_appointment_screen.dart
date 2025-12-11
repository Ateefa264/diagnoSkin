import 'package:flutter/material.dart';

class BookAppointmentPage extends StatefulWidget {
  const BookAppointmentPage({super.key});

  @override
  State<BookAppointmentPage> createState() => _BookAppointmentPageState();
}

class _BookAppointmentPageState extends State<BookAppointmentPage> {
  int selectedDate = 1;
  int selectedTime = 2;
  String appointmentType = "Video Call";

late List<String> dates;

@override
void initState() {
  super.initState();
  dates = generateDates();
}

List<String> generateDates() {
  List<String> d = [];
  DateTime today = DateTime.now();

  for (int i = 0; i < 30; i++) {   // next 30 days
    DateTime date = today.add(Duration(days: i));
    String day = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][date.weekday - 1];
    d.add("$day ${date.day}");
  }
  return d;
}
final List<String> times = [
  "9:00 AM",
  "9:30 AM",
  "10:00 AM",
  "10:30 AM",
  "11:00 AM",
  "11:30 AM",
  "12:00 PM",
  "12:30 PM",
  "1:00 PM",
  "1:30 PM",
  "2:00 PM",
  "2:30 PM",
  "3:00 PM",
  "3:30 PM",
  "4:00 PM",
  "4:30 PM",
  "5:00 PM",
];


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
                  backgroundImage: AssetImage("assets/doctor2.png"),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Dr. Michael Chen",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const Text(
                        "Dermatologist",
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
                const Text("PKR 1500", style: TextStyle(color: Colors.black87)),
              ],
            ),
          ),

          const SizedBox(height: 25),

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
                  onTap: () => setState(() => selectedDate = i),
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

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: times.length,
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
                      times[i],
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
              // Show a brief confirmation message then pop back to the previous screen
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Booking done successfully'),
                  duration: Duration(seconds: 2),
                ),
              );

              // Capture the navigator before the async gap to avoid using
              // BuildContext across an async callback (satisfies the analyzer).
              final navigator = Navigator.of(context);
              Future.delayed(const Duration(milliseconds: 1600), () {
                if (mounted) navigator.pop();
              });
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
