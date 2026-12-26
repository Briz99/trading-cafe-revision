import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

/// Lesson 6: split a margin gap between budget and actual into a volume
/// effect and a basis effect.
class MarginBridgeGenerator implements ExerciseGenerator {
  const new();

  @override
  String get id => 'margin_bridge';

  @override
  int get lesson => 6;

  @override
  String get title => 'Pont budget-réel';

  @override
  Exercise generate(RandomSource random) {
    final budgetTonnes = random.intStep(800, 1500, step: 50);
    final actualTonnes = budgetTonnes + random.signedNonZero(300, step: 50);
    final budgetBasis = random.intStep(150, 250, step: 5);
    final actualBasis = budgetBasis + random.signedNonZero(30, step: 5);
    final logistics = random.intStep(60, 120, step: 5);
    final budgetMargin = budgetBasis - logistics;

    final volumeEffect = (actualTonnes - budgetTonnes) * budgetMargin;
    final basisEffect = (actualBasis - budgetBasis) * actualTonnes;
    final total =
        actualTonnes * (actualBasis - logistics) - budgetTonnes * budgetMargin;

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'Budget : ${formatNumber(budgetTonnes)} t vendues avec une base '
          'captée de ${formatNumber(budgetBasis)} USD/t. Réel : '
          '${formatNumber(actualTonnes)} t et ${formatNumber(actualBasis)} '
          'USD/t. Les coûts logistiques sont de ${formatNumber(logistics)} '
          'USD/t dans les deux cas.',
      fields: [
        usdTotalAnswer(
          label: 'Effet volume',
          expected: volumeEffect.toDouble(),
          perTonne: budgetMargin.toDouble(),
          extraMistakes: [
            KnownMistake(
              value: ((actualTonnes - budgetTonnes) * budgetBasis).toDouble(),
              code: MistakeCode.grossInsteadOfNet,
            ),
            KnownMistake(
              value: ((actualTonnes - budgetTonnes) * (actualBasis - logistics))
                  .toDouble(),
              code: MistakeCode.bridgeWrongBase,
            ),
          ],
        ),
        usdTotalAnswer(
          label: 'Effet base',
          expected: basisEffect.toDouble(),
          perTonne: (actualBasis - budgetBasis).toDouble(),
          extraMistakes: [
            KnownMistake(
              value: ((actualBasis - budgetBasis) * budgetTonnes).toDouble(),
              code: MistakeCode.bridgeWrongBase,
            ),
          ],
        ),
        usdTotalAnswer(
          label: 'Écart total de marge',
          expected: total.toDouble(),
          perTonne: total.toDouble(),
        ),
      ],
      solution: [
        'Marge budgétée : ${formatNumber(budgetBasis)} − '
            '${formatNumber(logistics)} = ${formatNumber(budgetMargin)} USD/t.',
        'Effet volume : (${formatNumber(actualTonnes)} − '
            '${formatNumber(budgetTonnes)}) × ${formatNumber(budgetMargin)} = '
            '${formatSigned(volumeEffect)} USD.',
        'Effet base : (${formatNumber(actualBasis)} − '
            '${formatNumber(budgetBasis)}) × ${formatNumber(actualTonnes)} = '
            '${formatSigned(basisEffect)} USD.',
        'Les deux effets expliquent tout l’écart : '
            '${formatSigned(total)} USD.',
      ],
    );
  }
}
