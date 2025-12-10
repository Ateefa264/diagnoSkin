import 'package:flutter/material.dart';

class SkinResultScreen extends StatelessWidget {
  const SkinResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final padding = size.width * 0.05;
    final headingSize = size.width * 0.06;
    final cardRadius = size.width * 0.06;

    // Mock data
    final detectedIssues = ['Acne', 'Dry Skin', 'Redness / Irritation'];

    final summary =
        "Your uploaded image shows signs of mild acne and redness. These symptoms may be caused by clogged pores, dehydration, or skin sensitivity. Maintaining a proper skincare routine can significantly reduce these conditions.";

    final treatment =
        "• Use a gentle cleanser twice daily.\n• Apply a niacinamide-based serum to reduce redness.\n• Keep your skin moisturized using a non-comedogenic moisturizer.\n• Use sunscreen daily to prevent pigmentation.";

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
                    image: const DecorationImage(
                      image: AssetImage('assets/sample_skin.jpg'),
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
                        vertical: size.height * 0.015,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A5AE0), Color(0xFF4B8DF8)],
                        ),
                        borderRadius: BorderRadius.circular(cardRadius),
                      ),
                      child: Center(
                        child: Text(
                          issue,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: size.width * 0.045,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                    summary,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: size.width * 0.04,
                      height: 1.4,
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.03),

                // TREATMENT
                Text(
                  "Recommended Treatment",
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
                    treatment,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: size.width * 0.04,
                      height: 1.4,
                    ),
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
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      "Save Report & Go Back",
                      style: TextStyle(
                        fontSize: size.width * 0.045,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
