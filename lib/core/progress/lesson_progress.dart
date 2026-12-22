import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';

/// Progress summary of one lesson.
@immutable
class LessonProgress {
  const new({
    required this.lesson,
    required this.itemCount,
    required this.seenCount,
    required this.attempts,
    required this.correct,
  });

  final int lesson;
  final int itemCount;
  final int seenCount;
  final int attempts;
  final int correct;

  /// Share of correct answers, or null before any attempt.
  double? get successRate => attempts == 0 ? null : correct / attempts;
}

/// One summary per lesson, in lesson order. Pure.
List<LessonProgress> summariseByLesson(
  List<StudyItem> items,
  ProgressSnapshot snapshot,
) {
  final lessons = {for (final item in items) item.lesson}.toList()..sort();
  return [for (final lesson in lessons) _summarise(lesson, items, snapshot)];
}

LessonProgress _summarise(
  int lesson,
  List<StudyItem> items,
  ProgressSnapshot snapshot,
) {
  final ofLesson = items.where((item) => item.lesson == lesson).toList();
  final stats = [for (final item in ofLesson) ?snapshot.stats[item.id]];
  return LessonProgress(
    lesson: lesson,
    itemCount: ofLesson.length,
    seenCount: stats.length,
    attempts: stats.fold(0, (sum, s) => sum + s.attempts),
    correct: stats.fold(0, (sum, s) => sum + s.correct),
  );
}

/// Mistakes made at least once, most frequent first.
List<MapEntry<MistakeCode, int>> frequentMistakes(ProgressSnapshot snapshot) =>
    snapshot.mistakes.entries.where((entry) => entry.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
