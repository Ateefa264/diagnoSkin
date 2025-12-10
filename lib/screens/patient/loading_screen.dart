import 'package:flutter/material.dart';
import 'skin_results_screen.dart';

class LoadingScreen extends StatefulWidget {
  final String imagePath;
  const LoadingScreen({super.key, required this.imagePath});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();

    // Simulate AI analysis delay (replace with actual API call)
    Future.delayed(const Duration(seconds: 2), () async {
      if (!mounted) return;

      // Navigate to results screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SkinResultScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Theme colors for DiagnoSkin
    const gradientStart = Color(0xFF6A11CB);
    const gradientEnd = Color(0xFF2575FC);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [gradientStart, gradientEnd],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular loading animation
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 4,
            ),
            const SizedBox(height: 24),

            // Loading text
            const Text(
              "Analyzing your skin...\nPlease wait",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 16),

            // // Optional image preview
            // ClipRRect(
            //   borderRadius: BorderRadius.circular(12),
            //   child: Image.file(
            //     File(widget.imagePath),
            //     height: 160,
            //     width: 160,
            //     fit: BoxFit.cover,
            //   ),
            // ),

            // const SizedBox(height: 10),
            const Text(
              "AI is analyzing the uploaded image",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
