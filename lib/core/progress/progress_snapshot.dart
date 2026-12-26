import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/calendar.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';

/// Answer counts for one study item.
@immutable
class ItemStats {
  const new({this.attempts = 0, this.correct = 0});

  final int attempts;
  final int correct;

  ItemStats add({required bool wasCorrect}) => ItemStats(
    attempts: attempts + 1,
    correct: correct + (wasCorrect ? 1 : 0),
  );
}

/// Everything the app remembers about the learner. Immutable: every change
/// returns a new snapshot.
@immutable
class ProgressSnapshot {
  const new({
    this.states = const {},
    this.stats = const {},
    this.mistakes = const {},
    this.dailyAnswers = const {},
  });

  /// Reads a saved snapshot. Total: a malformed entry is skipped rather than
  /// losing the whole history; unreadable text gives an empty snapshot.
  factory fromJson(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      return const ProgressSnapshot();
    }
    if (decoded is! Map<String, Object?>) return const ProgressSnapshot();
    return ProgressSnapshot(
      states: _readStates(decoded['states']),
      stats: _readStats(decoded['stats']),
      mistakes: _readMistakes(decoded['mistakes']),
      dailyAnswers: _readDaily(decoded['daily']),
    );
  }

  /// Days of answer history kept for the daily goal.
  static const dailyHistoryDays = 90;

  /// Review schedule per study item id.
  final Map<String, ReviewState> states;

  final Map<String, ItemStats> stats;

  /// How often each typical mistake was made.
  final Map<MistakeCode, int> mistakes;

  /// Answers given per local day (`yyyy-mm-dd`), spaced reviews and free
  /// practice together.
  final Map<String, int> dailyAnswers;

  /// Answers given on [now]'s local day.
  int answersOn(DateTime now) => dailyAnswers[dayKey(now)] ?? 0;

  /// The snapshot after one review of [itemId]. Pure.
  ProgressSnapshot recordReview({
    required String itemId,
    required ReviewGrade grade,
    required DateTime now,
    List<MistakeCode> mistakesMade = const [],
  }) {
    final previous = states[itemId] ?? ReviewState.initial(now);
    return _withAnswer(
      itemId: itemId,
      wasCorrect: grade != ReviewGrade.again,
      now: now,
      mistakesMade: mistakesMade,
      states: {...states, itemId: review(previous, grade, now)},
    );
  }

  /// The snapshot after a free-practice answer: counted in the statistics
  /// and the daily goal, but the review schedule is left untouched. Pure.
  ProgressSnapshot recordPractice({
    required String itemId,
    required bool wasCorrect,
    required DateTime now,
    List<MistakeCode> mistakesMade = const [],
  }) => _withAnswer(
    itemId: itemId,
    wasCorrect: wasCorrect,
    now: now,
    mistakesMade: mistakesMade,
    states: states,
  );

  ProgressSnapshot _withAnswer({
    required String itemId,
    required bool wasCorrect,
    required DateTime now,
    required List<MistakeCode> mistakesMade,
    required Map<String, ReviewState> states,
  }) {
    final updatedMistakes = {...mistakes};
    for (final code in mistakesMade) {
      updatedMistakes[code] = (updatedMistakes[code] ?? 0) + 1;
    }
    final today = dayKey(now);
    final oldest = dayKey(now.subtract(const Duration(days: dailyHistoryDays)));
    return ProgressSnapshot(
      states: states,
      stats: {
        ...stats,
        itemId: (stats[itemId] ?? const ItemStats()).add(
          wasCorrect: wasCorrect,
        ),
      },
      mistakes: updatedMistakes,
      dailyAnswers: {
        for (final MapEntry(:key, :value) in dailyAnswers.entries)
          // Day keys sort as text: keep only the recent ones.
          if (key.compareTo(oldest) > 0) key: value,
        today: answersOn(now) + 1,
      },
    );
  }

  String toJson() => jsonEncode({
    'version': 1,
    'states': {
      for (final MapEntry(:key, :value) in states.entries)
        key: {
          'repetitions': value.repetitions,
          'easeFactor': value.easeFactor,
          'intervalDays': value.intervalDays,
          'dueAt': value.dueAt.toUtc().toIso8601String(),
        },
    },
    'stats': {
      for (final MapEntry(:key, :value) in stats.entries)
        key: {'attempts': value.attempts, 'correct': value.correct},
    },
    'mistakes': {
      for (final MapEntry(:key, :value) in mistakes.entries) key.name: value,
    },
    'daily': dailyAnswers,
  });
}

Map<String, ReviewState> _readStates(Object? raw) => {
  if (raw is Map<String, Object?>)
    for (final MapEntry(:key, :value) in raw.entries)
      if (value case {
        'repetitions': final int repetitions,
        'easeFactor': final num easeFactor,
        'intervalDays': final int intervalDays,
        'dueAt': final String dueAt,
      })
        if (DateTime.tryParse(dueAt) case final due?)
          key: ReviewState(
            repetitions: repetitions,
            easeFactor: easeFactor.toDouble(),
            intervalDays: intervalDays,
            dueAt: due,
          ),
};

Map<String, ItemStats> _readStats(Object? raw) => {
  if (raw is Map<String, Object?>)
    for (final MapEntry(:key, :value) in raw.entries)
      if (value case {
        'attempts': final int attempts,
        'correct': final int correct,
      })
        key: ItemStats(attempts: attempts, correct: correct),
};

Map<MistakeCode, int> _readMistakes(Object? raw) => {
  if (raw is Map<String, Object?>)
    for (final code in MistakeCode.values)
      if (raw[code.name] case final int count) code: count,
};

Map<String, int> _readDaily(Object? raw) => {
  if (raw is Map<String, Object?>)
    for (final MapEntry(:key, :value) in raw.entries)
      if (value case final int count) key: count,
};
