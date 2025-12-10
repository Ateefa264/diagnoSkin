import 'package:flutter/material.dart';
import '../patient/book_appointment_screen.dart';
import '../patient/my_appointments_screen.dart';
import '../patient/dashboard_screen.dart';
import '../patient/ai_scan_screen.dart';
import '../patient/journal.dart';
import '../patient/book_appointment_screen.dart';
import '../patient/chat_list_screen.dart';
import 'doctor_reccomentations_screen.dart';

class DoctorRecommendationPage extends StatefulWidget {
  const DoctorRecommendationPage({super.key});

  @override
  State<DoctorRecommendationPage> createState() =>
      _DoctorRecommendationPageState();
}

class _DoctorRecommendationPageState extends State<DoctorRecommendationPage> {
  int _selectedIndex = 2;

  final List<Map<String, dynamic>> doctors = [
    {
      "name": "Dr. Sarah Johnson",
      "specialty": "Dermatologist",
      "rating": 4.8,
      "experience": "12 years",
      "location": "New York, NY",
      "price": 150,
      "image": "assets/doctor1.png",
    },
    {
      "name": "Dr. Michael Chen",
      "specialty": "Dermatologist",
      "rating": 4.9,
      "experience": "15 years",
      "location": "Los Angeles, CA",
      "price": 180,
      "image": "assets/doctor2.png",
    },
    {
      "name": "Dr. Emily Rodriguez",
      "specialty": "Cosmetic Dermatologist",
      "rating": 4.7,
      "experience": "10 years",
      "location": "Miami, FL",
      "price": 120,
      "image": "assets/doctor3.png",
    },
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF4A56E2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Center(
                child: Text(
                  "DS",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "diagnoSkin",
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                Text(
                  "AI Skin Health Assistant",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Row(
              children: [
                _tab(isActive: true, text: "Find Doctors"),
                const SizedBox(width: 10),
                _tab(
                  isActive: false,
                  text: "My Appointments",
                  onTap: () {
                    // Navigate to My Appointments when the tab is tapped
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MyAppointmentsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            Wrap(spacing: 10, children: [_filterChip(true, "Dermatology")]),

            const SizedBox(height: 16),

            Expanded(
              child: ListView.builder(
                itemCount: doctors.length,
                itemBuilder: (context, index) {
                  final doc = doctors[index];
                  return DoctorCard(
                    name: doc["name"],
                    specialty: doc["specialty"],
                    rating: doc["rating"],
                    experience: doc["experience"],
                    location: doc["location"],
                    price: doc["price"],
                    imagePath: doc["image"],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });

          if (index == 0) {
            // Navigate to Dashboard
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          } else if (index == 1) {
            // Navigate to AI Scan Screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AIScanScreen()),
            );
          } else if (index == 2) {
            // Navigate to Doctor Recommendation Page (current page)
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DoctorRecommendationPage(),
              ),
            );
          } else if (index == 3) {
            // Navigate to Chat List Screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatListScreen()),
            );
          } else if (index == 4) {
            // Navigate to Journal Page
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const JournalPage()),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF4A5568),
        unselectedItemColor: const Color(0xFF718096),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt_rounded),
            label: 'Scan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_rounded),
            label: 'Doctors',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_rounded),
            label: 'Journal',
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required bool isActive,
    required String text,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: Container(
        height: 40,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            decoration: BoxDecoration(
              color: isActive ? Colors.white : const Color(0xFFE9EDF4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  color: isActive ? const Color(0xFF4A56E2) : Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(bool active, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF4A56E2) : const Color(0xFFE9EDF4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class DoctorCard extends StatelessWidget {
  final String name, specialty, experience, location, imagePath;
  final double rating;
  final int price;

  const DoctorCard({
    super.key,
    required this.name,
    required this.specialty,
    required this.rating,
    required this.experience,
    required this.location,
    required this.price,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(.1),
            spreadRadius: 2,
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(radius: 28, backgroundImage: AssetImage(imagePath)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(specialty, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 18, color: Colors.orange),
                        const SizedBox(width: 4),
                        Text("$rating"),
                        const SizedBox(width: 10),
                        Text(
                          "• $experience",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: Colors.grey,
                        ),
                        Text(
                          location,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                "\$$price",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ONLY BOOK BUTTON (NO CALL, NO AVAILABILITY)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BookAppointmentPage(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A56E2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(
                "Book",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
