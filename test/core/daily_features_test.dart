import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/backup/backup.dart';
import 'package:trading_cafe_revision/core/calendar.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/session/practice_planner.dart';
import 'package:trading_cafe_revision/core/settings/app_settings.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';

import '../helpers/fakes.dart';

void main() {
  group('calendar', () {
    test('days until arrival count calendar days, not hours', () {
      final arrival = DateTime(2027, 1, 19);
      expect(daysUntil(DateTime(2027, 1, 1, 23, 59), arrival), 18);
      expect(daysUntil(DateTime(2027, 1, 19, 7), arrival), 0);
      expect(daysUntil(DateTime(2027, 1, 20), arrival), -1);
    });

    test('day keys sort like dates', () {
      expect(dayKey(DateTime(2027, 1, 9)), '2027-01-09');
      expect(
        dayKey(DateTime(2026, 12, 31)).compareTo(dayKey(DateTime(2027))),
        lessThan(0),
      );
    });
  });

  group('daily answers', () {
    final morning = DateTime(2027, 1, 5, 8);

    test('reviews and practice both count towards the day', () {
      final snapshot = const ProgressSnapshot()
          .recordReview(itemId: 'a', grade: ReviewGrade.good, now: morning)
          .recordPractice(itemId: 'b', wasCorrect: false, now: morning);
      expect(snapshot.answersOn(morning), 2);
      expect(snapshot.answersOn(DateTime(2027, 1, 6)), 0);
    });

    test('practice leaves the review schedule alone', () {
      final snapshot = const ProgressSnapshot().recordPractice(
        itemId: 'b',
        wasCorrect: true,
        now: morning,
      );
      expect(snapshot.states, isEmpty);
      expect(snapshot.stats['b']!.correct, 1);
    });

    test('old days are dropped and the count survives JSON', () {
      var snapshot = const ProgressSnapshot().recordPractice(
        itemId: 'b',
        wasCorrect: true,
        now: DateTime(2026, 6),
      );
      snapshot = snapshot.recordPractice(
        itemId: 'b',
        wasCorrect: true,
        now: morning,
      );
      final restored = ProgressSnapshot.fromJson(snapshot.toJson());
      expect(restored.dailyAnswers.keys, ['2027-01-05']);
      expect(restored.answersOn(morning), 1);
    });
  });

  group('practice planner', () {
    test('keeps only the chosen kinds and lessons', () {
      final plan = planPractice(
        items: sampleItems,
        lessons: {1},
        kinds: {ItemKind.flashcard, ItemKind.quiz},
        size: 10,
        random: RandomSource(3),
      );
      expect(plan.map(kindOf).toSet(), {ItemKind.flashcard, ItemKind.quiz});
      expect(plan, hasLength(2), reason: 'no exercise to repeat');
    });

    test('repeats exercises to fill the session', () {
      final plan = planPractice(
        items: sampleItems,
        lessons: {1},
        kinds: ItemKind.values.toSet(),
        size: 10,
        random: RandomSource(3),
      );
      expect(plan, hasLength(10));
      expect(plan.where((i) => kindOf(i) == ItemKind.exercise).length, 8);
    });

    test('an empty filter gives an empty session', () {
      expect(
        planPractice(
          items: sampleItems,
          lessons: {9},
          kinds: ItemKind.values.toSet(),
          size: 10,
          random: RandomSource(3),
        ),
        isEmpty,
      );
    });
  });

  group('settings', () {
    test('round-trip through JSON', () {
      final settings = const AppSettings().copyWith(
        theme: ThemeChoice.dark,
        textScale: 1.2,
        reminderEnabled: true,
        reminderHour: 7,
        countdownDate: DateTime(2027, 2, 3),
      );
      expect(AppSettings.fromJson(settings.toJson()), settings);
    });

    test('bad values fall back to defaults or are clamped', () {
      final settings = AppSettings.fromJson(
        '{"theme":"neon","textScale":9,"dailyGoal":"x","reminderHour":40}',
      );
      expect(settings.theme, ThemeChoice.system);
      expect(settings.textScale, AppSettings.maxTextScale);
      expect(settings.dailyGoal, 20);
      expect(settings.reminderHour, 23);
      expect(AppSettings.fromJson('nope'), const AppSettings());
    });
  });

  group('backup', () {
    final progress = const ProgressSnapshot().recordReview(
      itemId: 'card:f1',
      grade: ReviewGrade.good,
      now: DateTime(2027, 1, 5),
    );
    final settings = const AppSettings().copyWith(dailyGoal: 30);

    test('a backup restores progress and settings', () {
      final text = buildBackup(
        progress: progress,
        settings: settings,
        now: DateTime(2027, 1, 5),
      );
      final read = readBackup(text) as BackupRead;
      expect(read.settings, settings);
      expect(read.progress.states, progress.states);
    });

    test('foreign, newer or broken files are rejected', () {
      expect(readBackup('not json'), isA<BackupRejected>());
      expect(readBackup('{"format":"other"}'), isA<BackupRejected>());
      expect(
        readBackup('{"format":"trading-cafe-revision","version":99}'),
        isA<BackupRejected>(),
      );
      expect(
        readBackup('{"format":"trading-cafe-revision","version":1}'),
        isA<BackupRejected>(),
      );
    });
  });
}
