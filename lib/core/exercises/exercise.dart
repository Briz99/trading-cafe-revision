import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';

/// A generated calculation exercise: a statement, the fields to answer and a
/// step-by-step solution. Values are immutable once generated.
@immutable
class Exercise {
  const new({
    required this.generatorId,
    required this.lesson,
    required this.title,
    required this.statement,
    required this.fields,
    required this.solution,
  });

  /// Id of the generator that produced it (stable, used for spaced review).
  final String generatorId;

  /// Course lesson this exercise trains (1 to 6).
  final int lesson;

  final String title;
  final String statement;
  final List<AnswerField> fields;

  /// Solution lines, shown after the answer is checked.
  final List<String> solution;
}

/// One thing the learner must answer.
@immutable
sealed class AnswerField {
  const new({required this.label});

  final String label;
}

/// A number to type, compared to [expected] within [tolerance].
final class NumericAnswer extends AnswerField {
  const new({
    required super.label,
    required this.expected,
    required this.unit,
    required this.tolerance,
    this.knownMistakes = const [],
  });

  final double expected;
  final String unit;

  /// Largest absolute gap still accepted as correct.
  final double tolerance;

  /// Wrong values a learner typically reaches, each with its cause.
  final List<KnownMistake> knownMistakes;
}

/// A pick among [options]; [correctIndex] is the right one.
final class ChoiceAnswer extends AnswerField {
  const new({
    required super.label,
    required this.options,
    required this.correctIndex,
  });

  final List<String> options;
  final int correctIndex;
}

/// A wrong value that a specific reasoning error produces.
@immutable
class KnownMistake {
  const new({required this.value, required this.code});

  final double value;
  final MistakeCode code;
}
