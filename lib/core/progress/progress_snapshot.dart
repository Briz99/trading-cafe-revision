import 'dart:convert';

import 'package:meta/meta.dart';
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
    );
  }

  /// Review schedule per study item id.
  final Map<String, ReviewState> states;

  final Map<String, ItemStats> stats;

  /// How often each typical mistake was made.
  final Map<MistakeCode, int> mistakes;

  /// The snapshot after one review of [itemId]. Pure.
  ProgressSnapshot recordReview({
    required String itemId,
    required ReviewGrade grade,
    required DateTime now,
    List<MistakeCode> mistakesMade = const [],
  }) {
    final previous = states[itemId] ?? ReviewState.initial(now);
    final updatedMistakes = {...mistakes};
    for (final code in mistakesMade) {
      updatedMistakes[code] = (updatedMistakes[code] ?? 0) + 1;
    }
    return ProgressSnapshot(
      states: {...states, itemId: review(previous, grade, now)},
      stats: {
        ...stats,
        itemId: (stats[itemId] ?? const ItemStats()).add(
          wasCorrect: grade != ReviewGrade.again,
        ),
      },
      mistakes: updatedMistakes,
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
