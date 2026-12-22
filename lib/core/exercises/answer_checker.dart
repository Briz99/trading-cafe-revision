import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';

/// Outcome of checking one answer.
@immutable
sealed class AnswerVerdict {
  const new();
}

final class CorrectAnswer extends AnswerVerdict {
  const new();
}

/// Wrong answer; [diagnosis] names the likely cause when one is recognised.
final class WrongAnswer extends AnswerVerdict {
  const new({this.diagnosis});

  final MistakeCode? diagnosis;
}

/// Checks a typed number against [field]. Total: never throws.
///
/// Order: exact match, then the generator's known mistakes, then generic
/// patterns (sign inverted, factor 10, factor 1 000).
AnswerVerdict checkNumeric(NumericAnswer field, double given) {
  bool near(double target) =>
      (given - target).abs() <= _toleranceFor(field, target);

  if (near(field.expected)) return const CorrectAnswer();
  for (final mistake in field.knownMistakes) {
    if (near(mistake.value)) return WrongAnswer(diagnosis: mistake.code);
  }
  final expected = field.expected;
  if (expected != 0) {
    if (near(-expected)) {
      return const WrongAnswer(diagnosis: MistakeCode.signInverted);
    }
    for (final factor in const [10.0, 0.1, -10.0, -0.1]) {
      if (near(expected * factor)) {
        return const WrongAnswer(diagnosis: MistakeCode.lotsTonnesMix);
      }
    }
    for (final factor in const [1000.0, 0.001]) {
      if (near(expected * factor)) {
        return const WrongAnswer(diagnosis: MistakeCode.kilogramTonneMix);
      }
    }
  }
  return const WrongAnswer();
}

/// Checks a choice. Total: an out-of-range index is simply wrong.
AnswerVerdict checkChoice(ChoiceAnswer field, int chosenIndex) =>
    chosenIndex == field.correctIndex
    ? const CorrectAnswer()
    : const WrongAnswer();

/// The field's tolerance, scaled when comparing against a much larger value
/// (a factor-10 or factor-1 000 mistake keeps the same relative precision).
double _toleranceFor(NumericAnswer field, double target) {
  final expected = field.expected.abs();
  if (expected == 0) return field.tolerance;
  final scale = target.abs() / expected;
  return scale > 1 ? field.tolerance * scale : field.tolerance;
}
