import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Lesson 4: month-end mark-to-market of a hedged stock.
class HedgedStockMtmGenerator implements ExerciseGenerator {
  const new();

  @override
  String get id => 'hedged_stock_mtm';

  @override
  int get lesson => 4;

  @override
  String get title => 'MTM d’un stock couvert';

  @override
  Exercise generate(RandomSource random) {
    final month = monthName(random.pick(robustaContractMonths));
    final lots = random.intStep(2, 20);
    final tonnes = lots * 10;
    final hedgePrice = random.intStep(2000, 3800, step: 10);
    final boughtBasis = random.intStep(-200, 100, step: 10);
    final purchasePrice = hedgePrice + boughtBasis;
    final futuresNow = hedgePrice + random.signedNonZero(300, step: 10);
    final marketBasis = boughtBasis + random.signedNonZero(60, step: 10);
    final marketValue = futuresNow + marketBasis;

    final stockPerTonne = marketValue - purchasePrice;
    final futuresPerTonne = hedgePrice - futuresNow;
    final basisChange = marketBasis - boughtBasis;

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'LDC détient ${formatNumber(tonnes)} t achetées à '
          '${formatNumber(purchasePrice)} USD/t ($month '
          '${formatSigned(boughtBasis)}), couvertes par la vente de '
          '${formatNumber(lots)} lots $month à ${formatNumber(hedgePrice)}. '
          'En fin de mois, le $month cote ${formatNumber(futuresNow)} et la '
          'base de marché de cette qualité est à '
          '${formatSigned(marketBasis)}.',
      fields: [
        usdPerTonneAnswer(
          label: 'Valeur de marché du stock',
          expected: marketValue.toDouble(),
          knownMistakes: [
            if (marketBasis != 0)
              KnownMistake(
                value: futuresNow.toDouble(),
                code: MistakeCode.flatPriceIncluded,
              ),
          ],
        ),
        usdTotalAnswer(
          label: 'MTM du stock',
          expected: (stockPerTonne * tonnes).toDouble(),
          perTonne: stockPerTonne.toDouble(),
        ),
        usdTotalAnswer(
          label: 'MTM des futures',
          expected: (futuresPerTonne * tonnes).toDouble(),
          perTonne: futuresPerTonne.toDouble(),
        ),
        usdTotalAnswer(
          label: 'P&L total',
          expected: (basisChange * tonnes).toDouble(),
          perTonne: basisChange.toDouble(),
        ),
      ],
      solution: [
        'Valeur de marché = future + base de marché : '
            '${formatNumber(futuresNow)} ${marketBasis < 0 ? '−' : '+'} '
            '${formatNumber(marketBasis.abs())} = '
            '${formatNumber(marketValue)} USD/t.',
        'MTM stock : (${formatNumber(marketValue)} − '
            '${formatNumber(purchasePrice)}) × ${formatNumber(tonnes)} = '
            '${formatSigned(stockPerTonne * tonnes)} USD.',
        'MTM futures (short) : (${formatNumber(hedgePrice)} − '
            '${formatNumber(futuresNow)}) × ${formatNumber(tonnes)} = '
            '${formatSigned(futuresPerTonne * tonnes)} USD.',
        'P&L = variation de base × tonnage : ${formatSigned(basisChange)} × '
            '${formatNumber(tonnes)} = ${formatSigned(basisChange * tonnes)} '
            'USD.',
      ],
    );
  }
}
