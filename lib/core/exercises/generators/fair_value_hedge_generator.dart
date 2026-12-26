import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

/// Lesson 5: a stock held at cost, hedged with futures, with and without a
/// fair value hedge on its ICE price component.
class FairValueHedgeGenerator implements ExerciseGenerator {
  const new();

  @override
  String get id => 'fair_value_hedge';

  @override
  int get lesson => 5;

  @override
  String get title => 'Couverture de juste valeur';

  @override
  Exercise generate(RandomSource random) {
    final lots = random.intStep(2, 30);
    final tonnes = lots * 10;
    final hedgePrice = random.intStep(2000, 3800, step: 10);
    final closingPrice = hedgePrice + random.signedNonZero(300, step: 10);
    final futuresResult = (hedgePrice - closingPrice) * tonnes;
    final stockAdjustment = -futuresResult;

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'Une entité tient ${formatNumber(tonnes)} t de café au coût, '
          'couvertes par la vente de ${formatNumber(lots)} lots à '
          '${formatNumber(hedgePrice)} USD/t. En fin de mois, le future cote '
          '${formatNumber(closingPrice)} ; la base n’a pas bougé.',
      fields: [
        usdTotalAnswer(
          label: 'P&L sans comptabilité de couverture',
          expected: futuresResult.toDouble(),
          perTonne: (hedgePrice - closingPrice).toDouble(),
        ),
        usdTotalAnswer(
          label: 'Ajustement du stock en couverture de juste valeur',
          expected: stockAdjustment.toDouble(),
          perTonne: (closingPrice - hedgePrice).toDouble(),
        ),
        const NumericAnswer(
          label: 'P&L avec couverture de juste valeur',
          expected: 0,
          unit: 'USD',
          tolerance: totalToleranceUsd,
        ),
      ],
      solution: [
        'Sans comptabilité de couverture, seuls les futures passent au '
            'résultat : (${formatNumber(hedgePrice)} − '
            '${formatNumber(closingPrice)}) × ${formatNumber(tonnes)} = '
            '${formatSigned(futuresResult)} USD. Le stock au coût ne bouge '
            'pas.',
        'En couverture de juste valeur, le stock est réévalué pour le risque '
            'couvert (le prix ICE) : ${formatSigned(stockAdjustment)} USD au '
            'résultat.',
        'Les deux se compensent : P&L de 0. La base, non couverte, '
            'apparaîtra à la vente.',
      ],
    );
  }
}
