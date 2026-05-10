import 'dart:io';
import 'package:flutter/material.dart';
import 'package:diagnoskin/services/local_skin_scan_storage.dart';
import 'package:diagnoskin/services/skin_classifier.dart';
import 'skin_results_screen.dart';

class LoadingScreen extends StatefulWidget {
  final String imagePath;
  const LoadingScreen({super.key, required this.imagePath});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  bool _analysisStarted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _runAnalysis();
    });
  }

  Future<void> _runAnalysis() async {
    if (_analysisStarted) return;
    _analysisStarted = true;
    try {
      final result = await SkinClassifierService().classify(
        File(widget.imagePath),
      );

      final saved = await LocalSkinScanStorage.saveScan(
        tempImagePath: widget.imagePath,
        result: result,
      );
      final displayImagePath = saved?.imagePath ?? widget.imagePath;

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SkinResultScreen(
            result: result,
            imagePath: displayImagePath,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _analysisStarted = false;
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Analysis failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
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
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 4,
            ),
            const SizedBox(height: 24),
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
