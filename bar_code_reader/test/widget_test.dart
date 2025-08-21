// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:bar_code_reader/main.dart';
import 'package:bar_code_reader/core/di/injection_container.dart' as di;

void main() {
  setUpAll(() async {
    await di.init();
  });

  testWidgets('App launches and shows welcome screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BarcodeReaderApp());

    // Verify that the welcome screen is displayed
    expect(find.text('Barcode Reader'), findsOneWidget);
    expect(find.text('Start Scanning'), findsOneWidget);
    expect(find.text('Features'), findsOneWidget);
  });

  testWidgets('Navigate to scanner when button pressed', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BarcodeReaderApp());

    // Find and tap the "Start Scanning" button
    await tester.tap(find.text('Start Scanning'));
    await tester.pumpAndSettle();

    // Verify that we navigate to the scanner screen
    expect(find.text('Barcode Scanner'), findsOneWidget);
  });
}
