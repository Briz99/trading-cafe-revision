import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/exercises/answer_checker.dart';
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';

void main() {
  const field = NumericAnswer(
    label: 'Résultat',
    expected: 6800,
    unit: 'USD',
    tolerance: 1,
    knownMistakes: [
      KnownMistake(value: 170, code: MistakeCode.perTonneNotTotal),
      KnownMistake(value: 5600, code: MistakeCode.rollCountedTwice),
    ],
  );

  MistakeCode? diagnosisOf(double given) =>
      switch (checkNumeric(field, given)) {
        CorrectAnswer() => null,
        WrongAnswer(:final diagnosis) => diagnosis,
      };

  test('accepts the expected value within tolerance', () {
    expect(checkNumeric(field, 6800), isA<CorrectAnswer>());
    expect(checkNumeric(field, 6800.9), isA<CorrectAnswer>());
    expect(checkNumeric(field, 6802), isA<WrongAnswer>());
  });

  test('recognises the generator-specific mistakes first', () {
    expect(diagnosisOf(170), MistakeCode.perTonneNotTotal);
    expect(diagnosisOf(5600), MistakeCode.rollCountedTwice);
  });

  test('recognises generic patterns', () {
    expect(diagnosisOf(-6800), MistakeCode.signInverted);
    expect(diagnosisOf(68000), MistakeCode.lotsTonnesMix);
    expect(diagnosisOf(680), MistakeCode.lotsTonnesMix);
    expect(diagnosisOf(6800000), MistakeCode.kilogramTonneMix);
  });

  test('gives no diagnosis for an unrecognised answer', () {
    expect(checkNumeric(field, 1234), isA<WrongAnswer>());
    expect(diagnosisOf(1234), isNull);
  });

  test('checks choices by index', () {
    const choice = ChoiceAnswer(
      label: 'Courbe',
      options: ['Contango', 'Backwardation'],
      correctIndex: 1,
    );
    expect(checkChoice(choice, 1), isA<CorrectAnswer>());
    expect(checkChoice(choice, 0), isA<WrongAnswer>());
    expect(checkChoice(choice, 9), isA<WrongAnswer>());
  });
}
