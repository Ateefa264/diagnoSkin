import 'package:flutter/material.dart';
import 'dart:io';
import '../services/skin_classifier.dart';

class SkinResultScreen extends StatelessWidget {
  final SkinResult result;
  final String imagePath;

  const SkinResultScreen({
    super.key,
    required this.result,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final padding = size.width * 0.05;
    final headingSize = size.width * 0.06;
    final cardRadius = size.width * 0.06;

    final detectedIssues = [
      _IssueItem(
        label: result.l1Label,
        confidence: result.l1Confidence,
        subtitle: "Disease Category",
      ),
      _IssueItem(
        label: result.l2Label,
        confidence: result.l2Confidence,
        subtitle: "Specific Condition",
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: size.width,
          height: size.height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0f1733), Color(0xFF1b2b4b)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      "Skin Analysis Result",
                      style: TextStyle(
                        fontSize: headingSize,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size.height * 0.02),

                // IMAGE PREVIEW
                Container(
                  height: size.height * 0.25,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(cardRadius),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(cardRadius),
                    child: Image.file(
                      File(imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.03),

                // DETECTED CONDITIONS
                Text(
                  "Detected Conditions",
                  style: TextStyle(
                    fontSize: headingSize * 0.9,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: size.height * 0.015),

                Column(
                  children: detectedIssues.map((issue) {
                    return Container(
                      margin: EdgeInsets.only(bottom: size.height * 0.015),
                      padding: EdgeInsets.symmetric(
                        vertical: size.height * 0.018,
                        horizontal: size.width * 0.05,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A5AE0), Color(0xFF4B8DF8)],
                        ),
                        borderRadius: BorderRadius.circular(cardRadius),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                issue.subtitle,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: size.width * 0.032,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                issue.label,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: size.width * 0.045,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${issue.confidence.toStringAsFixed(1)}%",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: size.width * 0.038,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                SizedBox(height: size.height * 0.03),

                // SUMMARY
                Text(
                  "Summary",
                  style: TextStyle(
                    fontSize: headingSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: size.height * 0.01),

                Container(
                  padding: EdgeInsets.all(size.width * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(cardRadius),
                  ),
                  child: Text(
                    "The AI detected ${result.l1Label} as the primary disease category "
                    "with ${result.l1Confidence.toStringAsFixed(1)}% confidence. "
                    "Further analysis identified it as ${result.l2Label} "
                    "with ${result.l2Confidence.toStringAsFixed(1)}% confidence. "
                    "Please consult a dermatologist for a professional diagnosis and treatment plan.",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: size.width * 0.04,
                      height: 1.4,
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.03),

                // DISCLAIMER
                Text(
                  "Important Notice",
                  style: TextStyle(
                    fontSize: headingSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: size.height * 0.01),

                Container(
                  padding: EdgeInsets.all(size.width * 0.04),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(cardRadius),
                    border: Border.all(color: Colors.orange.withOpacity(0.4)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "This result is generated by AI and is not a medical diagnosis. "
                          "Always consult a qualified dermatologist before starting any treatment.",
                          style: TextStyle(
                            color: Colors.orange.shade200,
                            fontSize: size.width * 0.037,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: size.height * 0.04),

                // BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        vertical: size.height * 0.018,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(cardRadius),
                      ),
                      backgroundColor: const Color(0xFF6A5AE0),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Go Back",
                      style: TextStyle(
                        fontSize: size.width * 0.045,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IssueItem {
  final String label;
  final double confidence;
  final String subtitle;

  _IssueItem({
    required this.label,
    required this.confidence,
    required this.subtitle,
  });
}