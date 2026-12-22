import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/progress/lesson_progress.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';

import '../helpers/fakes.dart';

void main() {
  final now = DateTime.utc(2027, 2, 1, 9);

  ProgressSnapshot sample() => const ProgressSnapshot()
      .recordReview(itemId: 'card:f1', grade: ReviewGrade.good, now: now)
      .recordReview(
        itemId: 'exercise:futures_result',
        grade: ReviewGrade.again,
        now: now,
        mistakesMade: [MistakeCode.signInverted],
      );

  test('records schedule, stats and mistakes', () {
    final snapshot = sample();
    expect(snapshot.states['card:f1']!.intervalDays, 1);
    expect(snapshot.stats['card:f1']!.correct, 1);
    expect(snapshot.stats['exercise:futures_result']!.correct, 0);
    expect(snapshot.mistakes[MistakeCode.signInverted], 1);
  });

  test('survives a JSON round trip', () {
    final original = sample();
    final restored = ProgressSnapshot.fromJson(original.toJson());
    expect(restored.states, original.states);
    expect(restored.mistakes, original.mistakes);
    expect(
      restored.stats['card:f1']!.attempts,
      original.stats['card:f1']!.attempts,
    );
  });

  test('skips malformed entries instead of losing everything', () {
    const text =
        '{"states":{"ok":{"repetitions":1,"easeFactor":2.5,'
        '"intervalDays":1,"dueAt":"2027-02-02T09:00:00.000Z"},'
        '"broken":{"repetitions":"x"}},'
        '"mistakes":{"signInverted":2,"unknownCode":5}}';
    final snapshot = ProgressSnapshot.fromJson(text);
    expect(snapshot.states.keys, ['ok']);
    expect(snapshot.mistakes, {MistakeCode.signInverted: 2});
  });

  test('unreadable text gives an empty snapshot', () {
    expect(ProgressSnapshot.fromJson('not json').states, isEmpty);
    expect(ProgressSnapshot.fromJson('[1,2]').states, isEmpty);
  });

  test('summarises progress by lesson', () {
    final lessons = summariseByLesson(sampleItems, sample());
    expect(lessons.single.lesson, 1);
    expect(lessons.single.itemCount, 3);
    expect(lessons.single.seenCount, 2);
    expect(lessons.single.successRate, 0.5);
    expect(frequentMistakes(sample()).single.key, MistakeCode.signInverted);
  });
}
