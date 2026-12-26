import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/features/course/course_screen.dart';
import 'package:trading_cafe_revision/features/course/exercises_screen.dart';
import 'package:trading_cafe_revision/features/simulators/bridge_simulator_screen.dart';

import '../helpers/fakes.dart';

void main() {
  final lessons = [
    for (var n = 1; n <= 6; n++)
      CourseLesson.parse(
        n,
        File('assets/course/lecon_$n.md').readAsStringSync(),
        exercises: File('assets/course/exercices_$n.md').readAsStringSync(),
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

  for (final lesson in lessons) {
    testWidgets('exercises of lesson ${lesson.number}: corrections stay '
        'hidden until asked for', (tester) async {
      await pumpPhone(tester, ExercisesScreen(lesson: lesson));
      expect(find.text('Correction'), findsNothing);
      for (var i = 0; i < 3; i++) {
        final button = find.text('Voir la correction').first;
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
      expect(find.text('Correction'), findsNWidgets(3));
    });
  }

  testWidgets('the exercises tab opens a lesson’s exercises', (tester) async {
    await pumpPhone(tester, const CourseScreen());
    await tester.tap(find.text('Exercices'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('rolls de futures'));
    await tester.pumpAndSettle();
    expect(find.text('Exercices de la leçon 3'), findsOneWidget);
  });

  testWidgets('P&L reads as written and numbers are not cut', (tester) async {
    await pumpPhone(tester, ExercisesScreen(lesson: lessons[3]));
    expect(find.textContaining('&amp;', findRichText: true), findsNothing);
    expect(find.textContaining('P&L', findRichText: true), findsWidgets);
    expect(
      find.textContaining('vendus à 2\u202F650', findRichText: true),
      findsOneWidget,
    );
  });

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
