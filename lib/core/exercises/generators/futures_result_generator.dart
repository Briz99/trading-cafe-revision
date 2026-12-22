import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Lesson 1: result of a futures position opened then closed.
class FuturesResultGenerator implements ExerciseGenerator {
  const new();

  @override
  String get id => 'futures_result';

  @override
  int get lesson => 1;

  @override
  String get title => 'Résultat sur futures';

  @override
  Exercise generate(RandomSource random) {
    final isShort = random.nextBool();
    final lots = random.intStep(2, 30);
    final tonnes = lots * 10;
    final month = monthName(random.pick(robustaContractMonths));
    final openPrice = random.intStep(1800, 4000, step: 5);
    final closePrice = openPrice + random.signedNonZero(400, step: 5);
    final perTonne = isShort ? openPrice - closePrice : closePrice - openPrice;
    final total = perTonne * tonnes;

    final statement = isShort
        ? 'LDC vend ${formatNumber(lots)} lots de robusta $month à '
              '${formatNumber(openPrice)} USD/t, puis les rachète à '
              '${formatNumber(closePrice)}.'
        : 'LDC achète ${formatNumber(lots)} lots de robusta $month à '
              '${formatNumber(openPrice)} USD/t, puis les revend à '
              '${formatNumber(closePrice)}.';

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement: '$statement Quel est son résultat ?',
      fields: [
        usdTotalAnswer(
          label: 'Résultat (négatif si perte)',
          expected: total.toDouble(),
          perTonne: perTonne.toDouble(),
        ),
      ],
      solution: [
        'Recette : prix de vente − prix d’achat, quel que soit l’ordre.',
        if (isShort)
          '${formatNumber(openPrice)} − ${formatNumber(closePrice)} = '
              '${formatSigned(perTonne)} USD/t.'
        else
          '${formatNumber(closePrice)} − ${formatNumber(openPrice)} = '
              '${formatSigned(perTonne)} USD/t.',
        '${formatNumber(lots)} lots × 10 t = ${formatNumber(tonnes)} t, '
            'donc ${formatSigned(perTonne)} × ${formatNumber(tonnes)} = '
            '${formatSigned(total)} USD.',
      ],
    );
  }
}
