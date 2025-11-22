import 'package:flutter/material.dart';
import '../../utils/responsive.dart';

class AdminRatingsScreen extends StatelessWidget {
  const AdminRatingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

    // Mock data - replace with actual data from backend
    final List<Map<String, dynamic>> ratings = [
      {
        'doctorName': 'Dr. Sarah Johnson',
        'rating': 5,
        'review': 'Excellent doctor! Very professional and helpful.',
        'userId': 'user_123',
        'date': '2024-01-15',
      },
      {
        'doctorName': 'Dr. Michael Chen',
        'rating': 4,
        'review': 'Good consultation, but waiting time was long.',
        'userId': 'user_456',
        'date': '2024-01-14',
      },
      {
        'doctorName': 'Dr. Emily Rodriguez',
        'rating': 5,
        'review': 'Amazing experience! Highly recommended.',
        'userId': 'user_789',
        'date': '2024-01-13',
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        title: Text(
          'User Ratings & Reviews',
          style: TextStyle(fontSize: rs(18), fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        surfaceTintColor: Colors.transparent,
      ),
      body: ratings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star_outline_rounded,
                    size: rs(64),
                    color: const Color(0xFF718096),
                  ),
                  SizedBox(height: rh(16)),
                  Text(
                    'No ratings yet',
                    style: TextStyle(
                      fontSize: rs(18),
                      color: const Color(0xFF718096),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(rw(16)),
              itemCount: ratings.length,
              itemBuilder: (context, index) {
                final rating = ratings[index];
                return _buildRatingCard(context, responsive, rating: rating);
              },
            ),
    );
  }

  Widget _buildRatingCard(
    BuildContext context,
    Responsive responsive, {
    required Map<String, dynamic> rating,
  }) {
    double rw(double value) => responsive.fromWidth(value);
    double rh(double value) => responsive.fromHeight(value);
    double rs(double value) => responsive.fromShortest(value);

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
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(rs(8)),
                  ),
                  child: Icon(
                    Icons.star_rounded,
                    size: rs(20),
                    color: const Color(0xFFD97706),
                  ),
                ),
                SizedBox(width: rw(12)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rating['doctorName'],
                        style: TextStyle(
                          fontSize: rs(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF2C3E50),
                        ),
                      ),
                      SizedBox(height: rh(4)),
                      Row(
                        children: List.generate(5, (index) {
                          return Icon(
                            index < rating['rating']
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: rs(16),
                            color: const Color(0xFFD97706),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: rh(12)),
            Divider(height: 1, color: const Color(0xFFE2E8F0)),
            SizedBox(height: rh(12)),
            Text(
              rating['review'],
              style: TextStyle(
                fontSize: rs(14),
                color: const Color(0xFF4A5568),
                height: 1.5,
              ),
            ),
            SizedBox(height: rh(12)),
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: rs(14),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(6)),
                Text(
                  'User ID: ${rating['userId']}',
                  style: TextStyle(
                    fontSize: rs(12),
                    color: const Color(0xFF718096),
                  ),
                ),
                SizedBox(width: rw(16)),
                Icon(
                  Icons.calendar_today_rounded,
                  size: rs(14),
                  color: const Color(0xFF718096),
                ),
                SizedBox(width: rw(6)),
                Text(
                  rating['date'],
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
    );
  }
}
