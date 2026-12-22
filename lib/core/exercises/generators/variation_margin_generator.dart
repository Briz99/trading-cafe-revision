import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Lesson 4: daily variation margin on a futures position over four days.
class VariationMarginGenerator implements ExerciseGenerator {
  const new();

  static const days = 4;

  @override
  String get id => 'variation_margin';

  @override
  int get lesson => 4;

  @override
  String get title => 'Appels de marge';

  @override
  Exercise generate(RandomSource random) {
    final isShort = random.nextBool();
    final sign = isShort ? -1 : 1;
    final month = monthName(random.pick(robustaContractMonths));
    final lots = random.intStep(2, 30);
    final tonnes = lots * 10;
    final openPrice = random.intStep(2000, 3800, step: 5);
    final settlements = <int>[openPrice];
    for (var day = 0; day < days; day++) {
      settlements.add(settlements.last + random.signedNonZero(90, step: 5));
    }
    final dailyPerTonne = [
      for (var day = 1; day <= days; day++)
        sign * (settlements[day] - settlements[day - 1]),
    ];
    final cumulativePerTonne = sign * (settlements.last - openPrice);
    final side = isShort ? 'short' : 'long';
    final traded = isShort ? 'vendus' : 'achetés';

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'LDC est $side ${formatNumber(lots)} lots $month, $traded à '
          '${formatNumber(openPrice)} USD/t. Les cours de compensation des '
          'quatre jours suivants sont '
          '${settlements.skip(1).map(formatNumber).join(', ')}. Indique la '
          'marge de variation de chaque jour (positive si reçue, négative si '
          'payée).',
      fields: [
        for (var day = 1; day <= days; day++)
          usdTotalAnswer(
            label: 'Jour $day',
            expected: (dailyPerTonne[day - 1] * tonnes).toDouble(),
            perTonne: dailyPerTonne[day - 1].toDouble(),
          ),
        usdTotalAnswer(
          label: 'Cumul sur 4 jours',
          expected: (cumulativePerTonne * tonnes).toDouble(),
          perTonne: cumulativePerTonne.toDouble(),
        ),
      ],
      solution: [
        if (isShort)
          'Short : LDC reçoit quand le cours baisse et paie quand il monte.'
        else
          'Long : LDC reçoit quand le cours monte et paie quand il baisse.',
        for (var day = 1; day <= days; day++)
          'Jour $day : ${formatNumber(settlements[day - 1])} → '
              '${formatNumber(settlements[day])}, soit '
              '${formatSigned(dailyPerTonne[day - 1])} × '
              '${formatNumber(tonnes)} = '
              '${formatSigned(dailyPerTonne[day - 1] * tonnes)} USD.',
        'Cumul : (${formatNumber(settlements.last)} − '
            '${formatNumber(openPrice)}) × ${formatNumber(tonnes)}, '
            '${isShort ? 'signe inversé pour un short' : 'pour un long'} : '
            '${formatSigned(cumulativePerTonne * tonnes)} USD.',
      ],
    );
  }
}
