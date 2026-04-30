// This is a basic Flutter widget test for FixPro app

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fixpro/main.dart';

void main() {
  testWidgets('FixPro app loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FixProApp());

    // Verify that the app loads
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
