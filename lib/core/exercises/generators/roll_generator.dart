import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Lesson 3: roll a short (stock) or long (fixed-price sale) hedge.
class RollGenerator implements ExerciseGenerator {
  const new();

  static const contango = 'Contango';
  static const backwardation = 'Backwardation';

  @override
  String get id => 'roll';

  @override
  int get lesson => 3;

  @override
  String get title => 'Rouler une couverture';

  @override
  Exercise generate(RandomSource random) {
    final shortHedge = random.nextBool();
    final nearIndex = random.intStep(0, robustaContractMonths.length - 1);
    final near = monthName(robustaContractMonths[nearIndex]);
    final far = monthName(
      robustaContractMonths[(nearIndex + 1) % robustaContractMonths.length],
    );
    final lots = random.intStep(2, 20);
    final tonnes = lots * 10;
    final nearPrice = random.intStep(2000, 3800, step: 10);
    final spread = random.signedNonZero(60, step: 5);
    final farPrice = nearPrice + spread;
    final isContango = spread > 0;
    // Short hedge: buy back near, sell far. Long hedge: the reverse.
    final rollPerTonne = shortHedge ? spread : -spread;
    final rollTotal = rollPerTonne * tonnes;

    final hedge = shortHedge
        ? 'LDC couvre un stock par la vente de'
        : 'LDC couvre une vente à prix fixe par l’achat de';
    final rightOperations = shortHedge
        ? 'Racheter $near, vendre $far'
        : 'Vendre $near, acheter $far';
    final wrongOperations = shortHedge
        ? 'Vendre $near, acheter $far'
        : 'Racheter $near, vendre $far';
    final rightFirst = random.nextBool();

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          '$hedge ${formatNumber(lots)} lots $near. Il roule sur $far : '
          'le $near cote ${formatNumber(nearPrice)} USD/t et le $far '
          '${formatNumber(farPrice)}.',
      fields: [
        ChoiceAnswer(
          label: 'Forme de la courbe',
          options: const [contango, backwardation],
          correctIndex: isContango ? 0 : 1,
        ),
        ChoiceAnswer(
          label: 'Opérations',
          options: rightFirst
              ? [rightOperations, wrongOperations]
              : [wrongOperations, rightOperations],
          correctIndex: rightFirst ? 0 : 1,
        ),
        usdTotalAnswer(
          label: 'Résultat du roll (négatif si coût)',
          expected: rollTotal.toDouble(),
          perTonne: rollPerTonne.toDouble(),
          extraMistakes: [
            KnownMistake(
              value: (rollTotal * lots).toDouble(),
              code: MistakeCode.lotsTonnesMix,
            ),
          ],
        ),
      ],
      solution: [
        if (isContango)
          'Le $far est plus cher que le $near : contango de '
              '${formatNumber(spread)} USD/t.'
        else
          'Le $near est plus cher que le $far : backwardation de '
              '${formatNumber(-spread)} USD/t.',
        if (shortHedge)
          'Couverture short : on rachète le $near à '
              '${formatNumber(nearPrice)} et on revend le $far à '
              '${formatNumber(farPrice)}, soit ${formatSigned(spread)} USD/t.'
        else
          'Couverture long : on revend le $near à '
              '${formatNumber(nearPrice)} et on rachète le $far à '
              '${formatNumber(farPrice)}, soit '
              '${formatSigned(-spread)} USD/t.',
        '${formatSigned(rollPerTonne)} × ${formatNumber(tonnes)} t = '
            '${formatSigned(rollTotal)} USD. On compte en tonnes ou en '
            'lots × 10, jamais les deux.',
      ],
    );
  }
}
