import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';

void main() {
  final files =
      Directory('assets/content')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  List<StudyCard> load(File file) => parseLessonFile(
    jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
  );

  int lessonOf(File file) =>
      int.parse(RegExp(r'lecon_(\d+)').firstMatch(file.path)!.group(1)!);

  test('lessons 1 to 4 each have a file', () {
    expect(files.map(lessonOf), containsAll(<int>[1, 2, 3, 4]));
  });

  test('every lesson file parses and carries cards of its lesson', () {
    for (final file in files) {
      final cards = load(file);
      expect(cards.map((card) => card.lesson).toSet(), {lessonOf(file)});
      expect(cards.whereType<Flashcard>(), isNotEmpty, reason: file.path);
      expect(cards.whereType<QuizCard>(), isNotEmpty, reason: file.path);
    }
  });

  test('card ids are unique across all lessons', () {
    final ids = [for (final file in files) ...load(file).map((c) => c.id)];
    expect(ids.toSet().length, ids.length);
  });

  test('quiz questions have at least two distinct options', () {
    for (final file in files) {
      for (final quiz in load(file).whereType<QuizCard>()) {
        expect(quiz.options.length, greaterThanOrEqualTo(2), reason: quiz.id);
        expect(
          quiz.options.toSet().length,
          quiz.options.length,
          reason: quiz.id,
        );
      }
    }
  });

  test('a quiz with an out-of-range answer is rejected', () {
    expect(
      () => parseLessonFile({
        'lesson': 1,
        'cards': [
          {
            'id': 'x',
            'type': 'quiz',
            'question': 'q',
            'options': ['a', 'b'],
            'correctIndex': 3,
            'explanation': 'e',
          },
        ],
      }),
      throwsFormatException,
    );
  });

  test('an unknown card type is rejected', () {
    expect(
      () => parseLessonFile({
        'lesson': 1,
        'cards': [
          {'id': 'x', 'type': 'poster'},
        ],
      }),
      throwsFormatException,
    );
  });
}
