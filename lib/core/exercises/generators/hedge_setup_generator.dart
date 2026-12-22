import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Lesson 1: choose the hedge direction, the number of lots and the month.
class HedgeSetupGenerator implements ExerciseGenerator {
  const new();

  static const sellFutures = 'Vendre des futures';
  static const buyFutures = 'Acheter des futures';

  @override
  String get id => 'hedge_setup';

  @override
  int get lesson => 1;

  @override
  String get title => 'Mettre en place une couverture';

  @override
  Exercise generate(RandomSource random) {
    final holdsStock = random.nextBool();
    final tonnes = random.intStep(20, 400, step: 10);
    final month = random.intStep(1, 12);
    final hedgeMonth = hedgeMonthFor(month);
    final lots = tonnes ~/ 10;
    final monthOptions = [
      for (final contract in robustaContractMonths) _capitalize(contract),
    ];

    final statement = holdsStock
        ? 'LDC Uganda achète ${formatNumber(tonnes)} t de robusta à prix '
              'fixe et prévoit de les vendre en ${monthName(month)}.'
        : 'LDC vend ${formatNumber(tonnes)} t de robusta à prix fixe à un '
              'torréfacteur, livrables en ${monthName(month)}, sans avoir '
              'encore acheté le café.';

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement: statement,
      fields: [
        ChoiceAnswer(
          label: 'Opération sur futures',
          options: const [sellFutures, buyFutures],
          correctIndex: holdsStock ? 0 : 1,
        ),
        NumericAnswer(
          label: 'Nombre de lots',
          expected: lots.toDouble(),
          unit: 'lots',
          tolerance: 0,
        ),
        ChoiceAnswer(
          label: 'Échéance',
          options: monthOptions,
          correctIndex: robustaContractMonths.indexOf(hedgeMonth),
        ),
      ],
      solution: [
        if (holdsStock)
          'Stock acheté, pas encore vendu : LDC est long physique, '
              'il vend des futures.'
        else
          'Café vendu, pas encore acheté : LDC est short physique, '
              'il achète des futures.',
        '${formatNumber(tonnes)} t / 10 t par lot = ${formatNumber(lots)} '
            'lots.',
        'Les échéances robusta sont janvier, mars, mai, juillet, septembre '
            'et novembre. Chacune entre en livraison peu avant son mois : '
            'pour une opération en ${monthName(month)}, on prend la '
            'suivante, ${monthName(hedgeMonth)}.',
      ],
    );
  }

  static String _capitalize(int month) {
    final name = monthName(month);
    return name[0].toUpperCase() + name.substring(1);
  }
}
