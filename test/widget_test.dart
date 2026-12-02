// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:actividad_sensores_multimedia/main.dart';

void main() {
  testWidgets('catalog shows products and the sensor entry point', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Productos destacados'), findsOneWidget);
    expect(find.text('Auriculares Bluetooth'), findsOneWidget);
    expect(find.byTooltip('Monitor de sensores'), findsOneWidget);
  });

  testWidgets('sensor entry point opens the monitor screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byTooltip('Monitor de sensores'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Monitor de Sensores'), findsOneWidget);
    expect(find.text('Probar audio manualmente'), findsOneWidget);
  });
}
