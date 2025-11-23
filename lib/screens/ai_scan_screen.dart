import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'loading_screen.dart';
import 'dashboard_screen.dart';
import 'ai_scan_screen.dart';
import 'journal.dart';
import 'book_appointment_screen.dart';
import 'chat_list_screen.dart';
import 'doctor_reccomentations_screen.dart';

class AIScanScreen extends StatefulWidget {
  const AIScanScreen({super.key});

  @override
  State<AIScanScreen> createState() => _AIScanScreenState();
}

class _AIScanScreenState extends State<AIScanScreen> {
  int _selectedIndex = 1;

  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  /// Picks an image from [source].
  ///
  /// If the picked image path has an extension of .png/.jpg/.jpeg, it will
  /// set the selected image and navigate to the `LoadingScreen` where upload
  /// or processing can occur. If the file is not a PNG/JPG, a SnackBar is shown.
  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked != null) {
      final path = picked.path.toLowerCase();
      final isValid =
          path.endsWith('.png') ||
          path.endsWith('.jpg') ||
          path.endsWith('.jpeg');
      if (!isValid) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please select an image in PNG or JPG format.'),
            ),
          );
        }
        return;
      }

      setState(() => _selectedImage = File(picked.path));

      // Navigate to loading screen to upload/process the image. Replace the
      // simulated upload in `LoadingScreen` with your real upload logic.
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LoadingScreen(imagePath: picked.path),
          ),
        );
      }
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double horizontalPadding = screenWidth * 0.04;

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
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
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
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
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
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "AI Scan",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),

            // Image Preview
            Container(
              height: screenWidth * 0.6,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: _selectedImage == null
                  ? const Center(
                      child: Text(
                        "No Image Selected",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.file(_selectedImage!, fit: BoxFit.cover),
                    ),
            ),

            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Camera"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A56E2),
                    foregroundColor: Colors.white,
                    minimumSize: Size(screenWidth * 0.36, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text("Gallery"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4A56E2),
                    foregroundColor: Colors.white,
                    minimumSize: Size(screenWidth * 0.36, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _selectedImage == null
                  ? null
                  : () {
                      // If user explicitly wants to "Scan with AI", validate and navigate
                      // to the loading screen (useful if user uploaded externally).
                      final path = _selectedImage?.path.toLowerCase() ?? '';
                      final isValid =
                          path.endsWith('.png') ||
                          path.endsWith('.jpg') ||
                          path.endsWith('.jpeg');
                      if (!isValid) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Selected image must be PNG or JPG.'),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              LoadingScreen(imagePath: _selectedImage!.path),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A56E2),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                "Scan with AI",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == 0) {
            // Navigate to Dashboard
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          }
          if (index == 1) {
            // Scan button - navigate to AI Scan Screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AIScanScreen()),
            );
            if (index == 0) {
              // Navigate to Dashboard
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DashboardScreen(),
                ),
              );
            }
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DoctorRecommendationPage(),
              ),
            );
          } else if (index == 3) {
            // Chat button - navigate to Chat List Screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ChatListScreen()),
            );
          } else if (index == 4) {
            // Journal button - navigate to Journal Screen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const JournalPage()),
            );
          } else {
            setState(() {
              _selectedIndex = index;
            });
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
}
