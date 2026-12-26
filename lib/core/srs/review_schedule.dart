import 'package:meta/meta.dart';

/// How well the learner recalled an item, on the SM-2 scale.
enum ReviewGrade {
  /// Failed: the item comes back within the same session.
  again(1),

  /// Correct, with real difficulty.
  hard(3),

  /// Correct.
  good(4),

  /// Correct and effortless.
  easy(5);

  new(this.quality);

  /// SM-2 quality, from 0 (blackout) to 5 (perfect).
  final int quality;
}

/// Spaced-repetition state of one item (flashcard, quiz or exercise type).
@immutable
class ReviewState {
  const new({
    required this.repetitions,
    required this.easeFactor,
    required this.intervalDays,
    required this.dueAt,
  });

  /// A new item, due immediately.
  factory initial(DateTime now) => ReviewState(
    repetitions: 0,
    easeFactor: initialEaseFactor,
    intervalDays: 0,
    dueAt: now,
  );

  static const initialEaseFactor = 2.5;
  static const minimumEaseFactor = 1.3;

  /// How soon a failed item comes back.
  static const relearnDelay = Duration(minutes: 10);

  /// Successful reviews in a row.
  final int repetitions;

  /// SM-2 ease factor: how fast the interval grows.
  final double easeFactor;

  final int intervalDays;
  final DateTime dueAt;

  bool isDue(DateTime now) => !dueAt.isAfter(now);

  @override
  bool operator ==(Object other) =>
      other is ReviewState &&
      other.repetitions == repetitions &&
      other.easeFactor == easeFactor &&
      other.intervalDays == intervalDays &&
      // Same instant, whether stored as local time or UTC.
      other.dueAt.isAtSameMomentAs(dueAt);

  @override
  int get hashCode => Object.hash(
    repetitions,
    easeFactor,
    intervalDays,
    dueAt.microsecondsSinceEpoch,
  );
}

/// Next state after a review graded [grade] at [now] (SM-2 algorithm).
///
/// A failure resets the streak and brings the item back after
/// [ReviewState.relearnDelay]; a success spaces it out: 1 day, 6 days, then
/// the previous interval times the ease factor.
ReviewState review(ReviewState state, ReviewGrade grade, DateTime now) {
  final quality = grade.quality;
  final missing = 5 - quality;
  final easeFactor =
      (state.easeFactor + (0.1 - missing * (0.08 + missing * 0.02))).clamp(
        ReviewState.minimumEaseFactor,
        double.infinity,
      );

  if (quality < 3) {
    return ReviewState(
      repetitions: 0,
      easeFactor: easeFactor,
      intervalDays: 0,
      dueAt: now.add(ReviewState.relearnDelay),
    );
  }
  final intervalDays = switch (state.repetitions) {
    0 => 1,
    1 => 6,
    _ => (state.intervalDays * easeFactor).round(),
  };
  return ReviewState(
    repetitions: state.repetitions + 1,
    easeFactor: easeFactor,
    intervalDays: intervalDays,
    dueAt: now.add(Duration(days: intervalDays)),
  );
}
