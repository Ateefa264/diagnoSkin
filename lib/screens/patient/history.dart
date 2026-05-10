import 'package:flutter/material.dart';

import 'scan_history_screen.dart';

/// AI skin scan history (stored on device). Delegates to [ScanHistoryScreen].
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => const ScanHistoryScreen();
}
