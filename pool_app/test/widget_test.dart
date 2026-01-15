// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pool_app/main.dart';

void main() {
  testWidgets('Pool app loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PoolApp());

    // Verify that the app title is displayed.
    expect(find.text('Registrar pileta'), findsOneWidget);
    expect(find.text('Cantidad de litros'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);
  });

  testWidgets('Pool form accepts input and shows confirmation', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PoolApp());

    // Enter text in the litros field.
    await tester.enterText(find.byType(TextField), '5000');

    // Tap the Guardar button.
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    // Verify that the snackbar appears with the correct message.
    expect(find.text('Pileta registrada con 5000 litros'), findsOneWidget);
  });
}

