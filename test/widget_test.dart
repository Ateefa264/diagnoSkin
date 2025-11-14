import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:diagnoskin/main.dart';

void main() {
  testWidgets("App loads without crashing", (WidgetTester tester) async {
    await tester.pumpWidget(const DiagnoSkinApp());

    // Check that the landing screen appears
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
