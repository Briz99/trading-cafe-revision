import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/core/simulators/bridge_simulation.dart';

List<CourseLesson> loadLessons() => [
  for (var n = 1; n <= 6; n++)
    CourseLesson.parse(
      n,
      File('assets/course/lecon_$n.md').readAsStringSync(),
      exercises: File('assets/course/exercices_$n.md').readAsStringSync(),
    ),
];

void main() {
  final lessons = loadLessons();

  test('every lesson has a title and searchable sections', () {
    for (final lesson in lessons) {
      expect(lesson.title, startsWith('Leçon ${lesson.number}'));
      expect(lesson.sections.length, greaterThan(3));
    }
  });

  test('every lesson has three exercises, each with its correction', () {
    for (final lesson in lessons) {
      expect(lesson.exercises, hasLength(3));
      for (final exercise in lesson.exercises) {
        expect(exercise.title, isNotEmpty);
        expect(exercise.statement, isNotEmpty);
        expect(exercise.solution, isNotEmpty);
      }
    }
  });

  test('lessons no longer hold exercises or corrections', () {
    for (final lesson in lessons) {
      expect(lesson.markdown, isNot(contains('### Exercices')));
      expect(lesson.markdown, isNot(contains('### Corrigé')));
    }
  });

  test('search finds exercises and marks them', () {
    final hits = searchCourse(lessons, 'arabica 262');
    expect(hits.single.section.isExercise, isTrue);
    expect(hits.single.section.heading, 'Exercice 1.1 : Arabica');
  });

  test('search ignores accents and case', () {
    final hits = searchCourse(lessons, 'ECHEANCES');
    expect(hits, isNotEmpty);
    expect(normalise(hits.first.section.text), contains('echeance'));
  });

  test('every word must match, and words match on their start', () {
    expect(searchCourse(lessons, 'contango backwardation'), isNotEmpty);
    expect(
      searchCourse(
        lessons,
        'couvert',
      ).any((hit) => normalise(hit.section.text).contains('couverture')),
      isTrue,
    );
    expect(searchCourse(lessons, 'zzzz introuvable'), isEmpty);
    expect(searchCourse(lessons, ' '), isEmpty);
  });

  test('heading matches come first', () {
    final hits = searchCourse(lessons, 'appels de marge');
    expect(normalise(hits.first.section.heading), contains('appels'));
  });

  test('plain text drops Markdown markers', () {
    expect(
      plainText('**Base** = *physique* − `future` | x |'),
      'Base = physique − future x',
    );
  });

  group('margin bridge', () {
    test('lesson 6 figures: 53 000 budget, 23 500 actual', () {
      expect(DeskMonth.budget.contribution, 53000);
      expect(DeskMonth.lessonActual.contribution, 23500);
      final effects = marginBridge(DeskMonth.budget, DeskMonth.lessonActual);
      expect(effects.map((e) => e.value).reduce((a, b) => a + b), -29500);
      expect(effects.first.value, -10000);
      expect(effects[1].value, 10000);
    });

    test('effects always add up to the whole gap', () {
      for (var tonnes = 600; tonnes <= 1600; tonnes += 250) {
        for (var basis = 120; basis <= 260; basis += 35) {
          final actual = DeskMonth.lessonActual.copyWith(
            tonnes: tonnes,
            basisCaptured: basis,
            fx: tonnes - basis,
          );
          final sum = marginBridge(
            DeskMonth.budget,
            actual,
          ).map((e) => e.value).reduce((a, b) => a + b);
          expect(sum, actual.contribution - DeskMonth.budget.contribution);
        }
      }
    });
  });
}
