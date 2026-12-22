import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Lesson 2: a hedged stock sold at a differential, then priced by the buyer.
class DifferentialSaleGenerator implements ExerciseGenerator {
  const new();

  @override
  String get id => 'differential_sale';

  @override
  int get lesson => 2;

  @override
  String get title => 'Vente en différentiel';

  @override
  Exercise generate(RandomSource random) {
    final month = monthName(random.pick(robustaContractMonths));
    final lots = random.intStep(3, 20);
    final tonnes = lots * 10;
    final hedgePrice = random.intStep(2000, 3800, step: 10);
    final boughtBasis = random.intStep(-250, -50, step: 10);
    final purchasePrice = hedgePrice + boughtBasis;
    final soldBasis = random.intStep(20, 200, step: 10);
    final fixingPrice = hedgePrice + random.signedNonZero(400, step: 10);
    final salePrice = fixingPrice + soldBasis;

    final physicalPerTonne = salePrice - purchasePrice;
    final futuresPerTonne = hedgePrice - fixingPrice;
    final basisGain = soldBasis - boughtBasis;

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'LDC détient ${formatNumber(tonnes)} t achetées à '
          '${formatNumber(purchasePrice)} USD/t, couvertes par la vente de '
          '${formatNumber(lots)} lots $month à ${formatNumber(hedgePrice)}. '
          'Il les vend « $month +${formatNumber(soldBasis)} », buyer’s '
          'call. Le client fixe quand le $month cote '
          '${formatNumber(fixingPrice)}.',
      fields: [
        usdPerTonneAnswer(
          label: 'Prix de vente',
          expected: salePrice.toDouble(),
          knownMistakes: [
            KnownMistake(
              value: fixingPrice.toDouble(),
              code: MistakeCode.flatPriceIncluded,
            ),
          ],
        ),
        usdPerTonneAnswer(
          label: 'Base achetée',
          expected: boughtBasis.toDouble(),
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
          expected: (basisGain * tonnes).toDouble(),
          perTonne: basisGain.toDouble(),
        ),
      ],
      solution: [
        'Prix de vente : ${formatNumber(fixingPrice)} + '
            '${formatNumber(soldBasis)} = ${formatNumber(salePrice)} USD/t.',
        'Base achetée : ${formatNumber(purchasePrice)} − '
            '${formatNumber(hedgePrice)} = ${formatSigned(boughtBasis)}.',
        'Physique : (${formatNumber(salePrice)} − '
            '${formatNumber(purchasePrice)}) × ${formatNumber(tonnes)} = '
            '${formatSigned(physicalPerTonne * tonnes)} USD.',
        'Futures : (${formatNumber(hedgePrice)} − '
            '${formatNumber(fixingPrice)}) × ${formatNumber(tonnes)} = '
            '${formatSigned(futuresPerTonne * tonnes)} USD.',
        'Total = base vendue − base achetée : ${formatSigned(soldBasis)} − '
            '(${formatSigned(boughtBasis)}) = ${formatSigned(basisGain)}, '
            'soit ${formatSigned(basisGain * tonnes)} USD. Le niveau de '
            'fixation ne compte pas.',
      ],
    );
  }
}
