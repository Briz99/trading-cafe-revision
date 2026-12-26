import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/features/course/course_screen.dart';
import 'package:trading_cafe_revision/features/simulators/bridge_simulator_screen.dart';

import '../helpers/fakes.dart';

void main() {
  final lessons = [
    for (var n = 1; n <= 6; n++)
      CourseLesson.parse(
        n,
        File('assets/course/lecon_$n.md').readAsStringSync(),
      ),
  ];

  Future<void> pumpPhone(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(course: lessons),
        child: MaterialApp(home: Scaffold(body: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final lesson in lessons) {
    testWidgets('lesson ${lesson.number} renders without error', (
      tester,
    ) async {
      await pumpPhone(tester, LessonScreen(lesson: lesson));
      expect(tester.takeException(), isNull);
      expect(find.byType(Table), findsWidgets);
    });
  }

  testWidgets('typing in the search box lists matching passages', (
    tester,
  ) async {
    await pumpPhone(tester, const CourseScreen());
    expect(find.text('physique, papier et couverture'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'EFP');
    await tester.pump();
    expect(find.textContaining('passage'), findsOneWidget);
    expect(find.textContaining('Leçon 2'), findsWidgets);
  });

  testWidgets('the bridge simulator opens on the lesson 6 month', (
    tester,
  ) async {
    await pumpPhone(tester, const BridgeSimulatorScreen());
    expect(tester.takeException(), isNull);
    expect(find.textContaining('29'), findsWidgets);
  });
}
