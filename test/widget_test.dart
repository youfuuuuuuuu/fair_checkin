import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fair_checkin/main.dart';

void main() {
  testWidgets('App load test', (WidgetTester tester) async {
    // 1. Change MyApp() to CareerFairApp()
    await tester.pumpWidget(const CareerFairApp());

    // 2. Since your app is a Fair Tracker, not a counter,
    // we just check if the title exists to verify it loaded.
    expect(find.text('Fair Tracker'), findsOneWidget);
  });
}
