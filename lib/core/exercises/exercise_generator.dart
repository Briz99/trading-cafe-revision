import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

/// Produces fresh instances of one kind of calculation exercise.
///
/// Implementations are pure: the same [RandomSource] seed always gives the
/// same exercise, and generation never throws.
abstract interface class ExerciseGenerator {
  /// Stable id, used to store the review state of this exercise kind.
  String get id;

  int get lesson;

  String get title;

  Exercise generate(RandomSource random);
}

/// Tolerance for a total in USD: one dollar.
const totalToleranceUsd = 1.0;

/// A USD total with the usual "forgot the tonnage" mistake attached.
NumericAnswer usdTotalAnswer({
  required String label,
  required double expected,
  required double perTonne,
  List<KnownMistake> extraMistakes = const [],
}) => NumericAnswer(
  label: label,
  expected: expected,
  unit: 'USD',
  tolerance: totalToleranceUsd,
  knownMistakes: [
    if (perTonne != expected)
      KnownMistake(value: perTonne, code: MistakeCode.perTonneNotTotal),
    ...extraMistakes,
  ],
);

/// A price or a basis in USD/t, expected exactly.
NumericAnswer usdPerTonneAnswer({
  required String label,
  required double expected,
  List<KnownMistake> knownMistakes = const [],
}) => NumericAnswer(
  label: label,
  expected: expected,
  unit: 'USD/t',
  tolerance: 0.5,
  knownMistakes: knownMistakes,
);
