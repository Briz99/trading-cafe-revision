import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

/// Lesson 1: convert a Ugandan purchase in UGX/kg to USD/t and a USD total.
class UgxConversionGenerator implements ExerciseGenerator {
  const new();

  @override
  String get id => 'ugx_conversion';

  @override
  int get lesson => 1;

  @override
  String get title => 'Achat en UGX';

  @override
  Exercise generate(RandomSource random) {
    final ugxPerKg = random.intStep(9000, 13000, step: 50);
    final ugxPerUsd = random.intStep(3600, 4400, step: 10);
    final tonnes = random.intStep(20, 300, step: 10);
    final usdPerTonne = ugxPerKg * 1000 / ugxPerUsd;
    final totalUsd = usdPerTonne * tonnes;

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'LDC Uganda achète ${formatNumber(tonnes)} t de robusta à '
          '${formatNumber(ugxPerKg)} UGX/kg. Le dollar vaut '
          '${formatNumber(ugxPerUsd)} UGX.',
      fields: [
        NumericAnswer(
          label: 'Prix en USD/t',
          expected: usdPerTonne,
          unit: 'USD/t',
          tolerance: 0.5,
          knownMistakes: [
            KnownMistake(
              value: ugxPerKg / ugxPerUsd,
              code: MistakeCode.kilogramTonneMix,
            ),
          ],
        ),
        NumericAnswer(
          label: 'Montant total en USD',
          expected: totalUsd,
          unit: 'USD',
          // The learner may total from a rounded price.
          tolerance: tonnes * 0.01 + totalToleranceUsd,
          knownMistakes: [
            KnownMistake(
              value: usdPerTonne,
              code: MistakeCode.perTonneNotTotal,
            ),
          ],
        ),
      ],
      solution: [
        '${formatNumber(ugxPerKg)} UGX/kg × 1 000 = '
            '${formatNumber(ugxPerKg * 1000)} UGX/t.',
        '${formatNumber(ugxPerKg * 1000)} / ${formatNumber(ugxPerUsd)} = '
            '${formatNumber(usdPerTonne, decimals: 2)} USD/t.',
        '${formatNumber(usdPerTonne, decimals: 2)} × '
            '${formatNumber(tonnes)} t = '
            '${formatNumber(totalUsd)} USD.',
      ],
    );
  }
}
