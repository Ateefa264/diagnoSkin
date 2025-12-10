import 'package:flutter/material.dart';

class RecommendationsPage extends StatelessWidget {
  const RecommendationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final recommendations = <Map<String, String>>[
      {
        'title': 'Aloe Vera Gel',
        'subtitle': 'Soothes irritation and hydrates skin',
        'icon': 'spa',
      },
      {
        'title': 'Honey Compress',
        'subtitle': 'Natural antibacterial — use as a spot treatment',
        'icon': 'local_hospital',
      },
      {
        'title': 'Oatmeal Bath',
        'subtitle': 'Relieves itching and calms inflammation',
        'icon': 'bathtub',
      },
      {
        'title': 'Green Tea Compress',
        'subtitle': 'Antioxidant-rich, reduces redness',
        'icon': 'emoji_food_beverage',
      },
      {
        'title': 'Cold Compress',
        'subtitle': 'Use to reduce swelling and redness',
        'icon': 'ac_unit',
      },
      {
        'title': 'Daily Sunscreen',
        'subtitle': 'Protects skin and prevents pigmentation',
        'icon': 'shield',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recommendations'),
        backgroundColor: const Color(0xFF7C3AED),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: recommendations.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = recommendations[index];
          IconData iconData = Icons.lightbulb_rounded;
          switch (item['icon']) {
            case 'spa':
              iconData = Icons.spa_rounded;
              break;
            case 'local_hospital':
              iconData = Icons.local_hospital_rounded;
              break;
            case 'bathtub':
              iconData = Icons.bathtub_rounded;
              break;
            case 'emoji_food_beverage':
              iconData = Icons.emoji_food_beverage_rounded;
              break;
            case 'ac_unit':
              iconData = Icons.ac_unit_rounded;
              break;
            case 'shield':
              iconData = Icons.shield_rounded;
              break;
          }

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(iconData, color: const Color(0xFFB45309)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['subtitle'] ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text(item['title'] ?? ''),
                                    content: Text(
                                      '${item['subtitle']}\n\nTip: Patch test before use and stop if irritation occurs.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              icon: const Icon(Icons.info_outline, size: 18),
                              label: const Text('Learn more'),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Saved to your tips'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.bookmark_border, size: 18),
                              label: const Text('Save'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
