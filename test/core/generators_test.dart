import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/exercises/answer_checker.dart';
import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_catalog.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

const seeds = 300;

double expectedOf(Exercise exercise, String label) => exercise.fields
    .whereType<NumericAnswer>()
    .firstWhere((field) => field.label == label)
    .expected;

List<Exercise> samples(String generatorId) {
  final generator = exerciseCatalog.firstWhere((g) => g.id == generatorId);
  return [
    for (var seed = 0; seed < seeds; seed++)
      generator.generate(RandomSource(seed)),
  ];
}

void expectHedgedTotal(String generatorId, List<String> parts, String total) {
  for (final exercise in samples(generatorId)) {
    final sum = parts
        .map((label) => expectedOf(exercise, label))
        .reduce((a, b) => a + b);
    expect(sum, expectedOf(exercise, total), reason: exercise.statement);
  }
}

void main() {
  test('generator ids are unique and lessons are 1 to 6', () {
    final ids = exerciseCatalog.map((g) => g.id).toList();
    expect(ids.toSet().length, ids.length);
    for (final generator in exerciseCatalog) {
      expect(generator.lesson, inInclusiveRange(1, 6));
    }
  });

  for (final generator in exerciseCatalog) {
    group(generator.id, () {
      test('is deterministic for a given seed', () {
        final a = generator.generate(RandomSource(42));
        final b = generator.generate(RandomSource(42));
        expect(a.statement, b.statement);
        expect(a.solution, b.solution);
      });

      test('its own expected answers are graded correct', () {
        for (var seed = 0; seed < seeds; seed++) {
          final exercise = generator.generate(RandomSource(seed));
          expect(exercise.statement, isNotEmpty);
          expect(exercise.solution, isNotEmpty);
          expect(exercise.fields, isNotEmpty);
          for (final field in exercise.fields) {
            final reason = '${generator.id} seed $seed ${field.label}';
            switch (field) {
              case NumericAnswer():
                expect(field.expected.isFinite, isTrue, reason: reason);
                expect(
                  checkNumeric(field, field.expected),
                  isA<CorrectAnswer>(),
                  reason: reason,
                );
              case ChoiceAnswer():
                expect(
                  field.correctIndex,
                  inInclusiveRange(0, field.options.length - 1),
                  reason: reason,
                );
                expect(
                  field.options.toSet().length,
                  field.options.length,
                  reason: reason,
                );
            }
          }
        }
      });

      test('its known mistakes are never accepted as correct', () {
        for (var seed = 0; seed < seeds; seed++) {
          final exercise = generator.generate(RandomSource(seed));
          for (final field in exercise.fields.whereType<NumericAnswer>()) {
            for (final mistake in field.knownMistakes) {
              expect(
                checkNumeric(field, mistake.value),
                isA<WrongAnswer>(),
                reason: '${generator.id} seed $seed ${field.label}',
              );
            }
          }
        }
      });
    });
  }

  test('a hedged position earns its basis change times the tonnage', () {
    expectHedgedTotal('basis_change', [
      'Résultat physique',
      'Résultat futures',
    ], 'Total');
    expectHedgedTotal('differential_sale', [
      'Résultat physique',
      'Résultat futures',
    ], 'Total');
    expectHedgedTotal('hedged_stock_mtm', [
      'MTM du stock',
      'MTM des futures',
    ], 'P&L total');
  });

  test('volume and basis effects explain the whole margin gap', () {
    expectHedgedTotal('margin_bridge', [
      'Effet volume',
      'Effet base',
    ], 'Écart total de marge');
  });

  test('the cash flow hedge splits the gain between OCI and P&L', () {
    expectHedgedTotal('cash_flow_hedge_fx', [
      'Montant en OCI',
      'Montant au résultat (inefficacité)',
    ], 'Résultat du contrat de change');
  });

  test('a fair value hedge offsets the futures exactly', () {
    expectHedgedTotal('fair_value_hedge', [
      'P&L sans comptabilité de couverture',
      'Ajustement du stock en couverture de juste valeur',
    ], 'P&L avec couverture de juste valeur');
  });

  test('daily variation margins add up to the cumulative', () {
    expectHedgedTotal('variation_margin', [
      for (var day = 1; day <= 4; day++) 'Jour $day',
    ], 'Cumul sur 4 jours');
  });

  test('the number of lots is a whole number', () {
    for (final exercise in samples('hedge_setup')) {
      final lots = expectedOf(exercise, 'Nombre de lots');
      expect(lots, lots.roundToDouble());
      expect(lots, greaterThanOrEqualTo(2));
    }
  });
}
