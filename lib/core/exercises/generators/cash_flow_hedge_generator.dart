import 'package:trading_cafe_revision/core/exercises/exercise.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

/// Lesson 5: forecast EUR sales hedged by selling EUR forward, in a USD
/// entity: effective part in OCI, the rest in profit or loss.
class CashFlowHedgeGenerator implements ExerciseGenerator {
  const new();

  static const _months = ['février', 'mars', 'avril', 'mai', 'juin'];

  @override
  String get id => 'cash_flow_hedge_fx';

  @override
  int get lesson => 5;

  @override
  String get title => 'Couverture de flux en euros';

  @override
  Exercise generate(RandomSource random) {
    final month = random.pick(_months);
    final euros = random.intStep(200000, 2000000, step: 50000);
    // Rates in ten-thousandths of a dollar, to keep the sums exact.
    final forward = random.intStep(10200, 11500, step: 10);
    final move = random.intStep(50, 400, step: 10);
    final closing = forward + (random.nextBool() ? move : -move);
    final gain = (forward - closing) * euros ~/ 10000;
    final effectiveShare = random.intStep(85, 99);
    final hypothetical = -(gain * effectiveShare ~/ 100);
    final oci = -hypothetical;
    final ineffective = gain - oci;
    final guaranteed = forward * euros ~/ 10000;
    String rate(int value) => formatNumber(value / 10000, decimals: 4);

    return Exercise(
      generatorId: id,
      lesson: lesson,
      title: title,
      statement:
          'LDC Uganda, qui tient ses comptes en USD, prévoit '
          '${formatNumber(euros)} EUR de ventes en $month et vend ce montant à '
          'terme à ${rate(forward)}. À la clôture, le terme $month vaut '
          '${rate(closing)} ; le dérivé hypothétique a varié de '
          '${formatSigned(hypothetical)} USD.',
      fields: [
        usdTotalAnswer(
          label: 'Résultat du contrat de change',
          expected: gain.toDouble(),
          perTonne: gain.toDouble(),
        ),
        usdTotalAnswer(
          label: 'Montant en OCI',
          expected: oci.toDouble(),
          perTonne: oci.toDouble(),
          extraMistakes: [
            if ((gain - oci).abs() > 2 * totalToleranceUsd)
              KnownMistake(
                value: gain.toDouble(),
                code: MistakeCode.ociWholeGain,
              ),
          ],
        ),
        usdTotalAnswer(
          label: 'Montant au résultat (inefficacité)',
          expected: ineffective.toDouble(),
          perTonne: ineffective.toDouble(),
        ),
        usdTotalAnswer(
          label: 'Montant en USD garanti pour les ventes',
          expected: guaranteed.toDouble(),
          perTonne: guaranteed.toDouble(),
        ),
      ],
      solution: [
        'LDC a vendu les euros à terme : il gagne si l’euro baisse. '
            '(${rate(forward)} − ${rate(closing)}) × ${formatNumber(euros)} = '
            '${formatSigned(gain)} USD.',
        'En OCI, le plus petit des deux en valeur absolue : '
            '${formatSigned(oci)} USD.',
        'Le reste passe au résultat : ${formatSigned(gain)} − '
            '(${formatSigned(oci)}) = ${formatSigned(ineffective)} USD.',
        'Le cours de ${rate(forward)} est garanti : environ '
            '${formatNumber(guaranteed)} USD pour ${formatNumber(euros)} EUR.',
      ],
    );
  }
}
