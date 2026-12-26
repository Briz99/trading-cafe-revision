import 'package:flutter/foundation.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/exercises/answer_checker.dart';
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/session/practice_planner.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';

/// One step of a session, ready to display.
@immutable
sealed class SessionEntry {
  const new(this.item);

  final StudyItem item;
}

final class FlashcardEntry extends SessionEntry {
  const new(super.item, this.card);

  final Flashcard card;
}

/// A quiz with its options in display order: `order[displayIndex]` is the
/// index of that option in the card.
final class QuizEntry extends SessionEntry {
  const new(super.item, this.card, this.order);

  final QuizCard card;
  final List<int> order;
}

final class ExerciseEntry extends SessionEntry {
  const new(super.item, this.exercise);

  final Exercise exercise;
}

/// Where the learner is on the current entry.
@immutable
sealed class EntryStage {
  const new();
}

final class Answering extends EntryStage {
  const new();
}

final class FlashcardRevealed extends EntryStage {
  const new();
}

final class QuizAnswered extends EntryStage {
  const new({required this.chosenIndex, required this.isCorrect});

  /// Index of the chosen option in the card (not the display index).
  final int chosenIndex;
  final bool isCorrect;
}

final class ExerciseChecked extends EntryStage {
  const new({required this.verdicts});

  /// One verdict per field, in field order.
  final List<AnswerVerdict> verdicts;

  bool get isCorrect => verdicts.every((v) => v is CorrectAnswer);
}

/// What the learner typed or picked for one exercise field.
@immutable
sealed class FieldInput {
  const new();
}

final class NumericInput extends FieldInput {
  const new(this.text);

  final String text;
}

final class ChoiceInput extends FieldInput {
  const new(this.index);

  /// Chosen option, or null when nothing was picked.
  final int? index;
}

@immutable
class SessionState {
  const new({
    required this.queue,
    this.position = 0,
    this.stage = const Answering(),
    this.answered = 0,
    this.correct = 0,
  });

  final List<SessionEntry> queue;
  final int position;
  final EntryStage stage;

  /// Answers given so far, retries included.
  final int answered;
  final int correct;

  bool get isEmpty => queue.isEmpty;

  bool get isFinished => position >= queue.length;

  SessionEntry get current => queue[position];

  /// Share of the queue already done, for the progress bar.
  double get completion => queue.isEmpty ? 1 : position / queue.length;

  SessionState copyWith({
    List<SessionEntry>? queue,
    int? position,
    EntryStage? stage,
    int? answered,
    int? correct,
  }) => SessionState(
    queue: queue ?? this.queue,
    position: position ?? this.position,
    stage: stage ?? this.stage,
    answered: answered ?? this.answered,
    correct: correct ?? this.correct,
  );
}

/// What kind of session to run.
@immutable
sealed class SessionRequest {
  const new();
}

/// The spaced-repetition session of the day: due items, then new ones.
final class DailySessionRequest extends SessionRequest {
  const new();

  @override
  bool operator ==(Object other) => other is DailySessionRequest;

  @override
  int get hashCode => (DailySessionRequest).hashCode;
}

/// Free practice: chosen lessons and kinds, outside the review schedule.
final class PracticeSessionRequest extends SessionRequest {
  const new({required this.lessons, required this.kinds, required this.size});

  final Set<int> lessons;
  final Set<ItemKind> kinds;
  final int size;

  @override
  bool operator ==(Object other) =>
      other is PracticeSessionRequest &&
      other.size == size &&
      setEquals(other.lessons, lessons) &&
      setEquals(other.kinds, kinds);

  @override
  int get hashCode => Object.hash(
    size,
    Object.hashAllUnordered(lessons),
    Object.hashAllUnordered(kinds),
  );
}
