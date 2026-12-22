import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Lesson 2: a hedged stock over a week where the basis moves.
class BasisChangeGenerator implements ExerciseGenerator {
  const new();

  @override
  String get id => 'basis_change';

  @override
  int get lesson => 2;

  @override
  String get title => 'Variation de base sur un stock couvert';

  @override
  Exercise generate(RandomSource random) {
    final month = monthName(random.pick(robustaContractMonths));
    final lots = random.intStep(2, 20);
    final tonnes = lots * 10;
    final futuresStart = random.intStep(1800, 4000, step: 10);
    final basisStart = random.intStep(-200, 250, step: 10);
    final futuresEnd = futuresStart + random.signedNonZero(200, step: 10);
    final basisEnd = basisStart + random.signedNonZero(60, step: 10);
    final physicalStart = futuresStart + basisStart;
    final physicalEnd = futuresEnd + basisEnd;

    final physicalPerTonne = physicalEnd - physicalStart;
    final futuresPerTonne = futuresStart - futuresEnd;
    final basisChange = basisEnd - basisStart;

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'Lundi, un lot de robusta FOB Mombasa vaut '
          '${formatNumber(physicalStart)} USD/t et le $month cote '
          '${formatNumber(futuresStart)}. Lundi suivant, le physique vaut '
          '${formatNumber(physicalEnd)} et le $month '
          '${formatNumber(futuresEnd)}. LDC détient ${formatNumber(tonnes)} '
          't de ce café, couvertes par la vente de ${formatNumber(lots)} '
          'lots $month à ${formatNumber(futuresStart)}.',
      fields: [
        usdPerTonneAnswer(
          label: 'Base au départ',
          expected: basisStart.toDouble(),
        ),
        usdPerTonneAnswer(
          label: 'Base à la fin',
          expected: basisEnd.toDouble(),
        ),
        usdTotalAnswer(
          label: 'Résultat physique',
          expected: (physicalPerTonne * tonnes).toDouble(),
          perTonne: physicalPerTonne.toDouble(),
        ),
        usdTotalAnswer(
          label: 'Résultat futures',
          expected: (futuresPerTonne * tonnes).toDouble(),
          perTonne: futuresPerTonne.toDouble(),
        ),
        usdTotalAnswer(
          label: 'Total',
          expected: (basisChange * tonnes).toDouble(),
          perTonne: basisChange.toDouble(),
        ),
      ],
      solution: [
        'Base = physique − future : ${formatSigned(basisStart)} au départ, '
            '${formatSigned(basisEnd)} à la fin.',
        'Physique : ${formatSigned(physicalPerTonne)} × '
            '${formatNumber(tonnes)} = '
            '${formatSigned(physicalPerTonne * tonnes)} USD.',
        'Futures (short) : ${formatNumber(futuresStart)} − '
            '${formatNumber(futuresEnd)} = ${formatSigned(futuresPerTonne)}, '
            'soit ${formatSigned(futuresPerTonne * tonnes)} USD.',
        'Vérification : un stock couvert est long base. '
            '${formatSigned(basisChange)} × ${formatNumber(tonnes)} = '
            '${formatSigned(basisChange * tonnes)} USD.',
      ],
    );
  }
}
