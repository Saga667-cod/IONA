import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flater_iona/screens/weather_screen.dart';
import 'package:flater_iona/screens/sugar_screen.dart';
import 'package:flater_iona/screens/setup_screen.dart';
import 'package:flater_iona/main.dart';

void main() {
  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('IONA home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const IonaApp());
    await tester.pump();

    expect(find.text('IONA'), findsOneWidget);
    expect(find.text('Lung Capacity'), findsOneWidget);
    expect(find.text('Daily Streak'), findsOneWidget);
    expect(find.text('Training'), findsOneWidget);
    expect(find.text('Breath Volume'), findsOneWidget);

    await teardown(tester);
  });

  testWidgets('home carousel swipes to next card', (WidgetTester tester) async {
    await tester.pumpWidget(const IonaApp());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Lung Capacity'), findsOneWidget);

    await tester.drag(
      find.byType(PageView),
      const Offset(-420, 0),
      warnIfMissed: false,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Airflow Speed'), findsOneWidget);
    expect(find.text('Lung Capacity'), findsNothing);

    await teardown(tester);
  });

  testWidgets('Weather screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WeatherScreen()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Weather'), findsOneWidget);
    expect(find.text('Mood'), findsOneWidget);
    expect(find.text('Skin'), findsOneWidget);
    expect(find.text('9 3'), findsOneWidget);

    await teardown(tester);
  });

  testWidgets('Sugar screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SugarScreen()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Sugar'), findsOneWidget);
    expect(find.text('Average Glucose'), findsOneWidget);
    expect(find.text('Time in range'), findsOneWidget);
    expect(find.text('Variability'), findsOneWidget);
    expect(find.text('Vitamin D'), findsOneWidget);
    expect(find.text('Spikes'), findsOneWidget);

    await teardown(tester);
  });

  testWidgets('Setup screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Complete setup'), findsOneWidget);
    expect(find.text('Reminder'), findsOneWidget);
    expect(find.text('hours'), findsOneWidget);
    expect(find.text('Start tracking'), findsOneWidget);

    await teardown(tester);
  });
}