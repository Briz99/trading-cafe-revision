import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/simulators/bridge_simulation.dart';
import 'package:trading_cafe_revision/core/visuals/waterfall.dart';

/// Lesson 4: the 100 t example on one day of the week of 11 December, USD.
@immutable
class HedgeDay {
  const new({required this.date, required this.futuresPrice});

  static const tonnes = 100;
  static const hedgePrice = 2650;

  final String date;
  final int futuresPrice;

  /// Unrealised result of the stock, basis unchanged.
  int get stock => (futuresPrice - hedgePrice) * tonnes;

  /// Result of the sold futures, settled in cash through margin calls.
  int get futures => -stock;

  int get profit => stock + futures;

  /// Only the futures have moved cash; the stock pays at the sale.
  int get cash => futures;
}

const hedgeWeek = [
  HedgeDay(date: '11/12', futuresPrice: 2650),
  HedgeDay(date: '15/12', futuresPrice: 2564),
  HedgeDay(date: '18/12', futuresPrice: 2779),
];

/// Lesson 3's rolled hedge, split between settled and open results, USD.
@immutable
class RealisedStage {
  const new({
    required this.label,
    required this.realised,
    required this.unrealised,
    required this.comment,
  });

  final String label;
  final int realised;
  final int unrealised;
  final String comment;

  int get total => realised + unrealised;
}

const rollStages = [
  RealisedStage(
    label: 'Avant le roll',
    realised: 0,
    unrealised: 0,
    comment:
        'Tout est encore ouvert : les futures mars gagnent 23 000, le stock '
        'perd 23 000. Le latent net est nul.',
  ),
  RealisedStage(
    label: 'Après le roll',
    realised: 23000,
    unrealised: -23000,
    comment:
        'Les futures mars sont rachetés : leur gain est acquis. La perte du '
        'stock, elle, reste latente. Lire le réalisé seul serait trompeur.',
  ),
  RealisedStage(
    label: 'Après la vente',
    realised: 4000,
    unrealised: 0,
    comment:
        'Physique −27 000 (coûts compris), futures mars +23 000, futures mai '
        '+8 000 : tout est acquis, il reste +4 000.',
  ),
];

/// Lesson 5: the same hedge at cost, month by month, USD, commercial margin
/// left out.
@immutable
class TimingPeriod {
  const new({
    required this.label,
    required this.without,
    required this.withHedgeAccounting,
  });

  final String label;
  final int without;
  final int withHedgeAccounting;
}

const hedgeTiming = [
  TimingPeriod(
    label: 'Décembre : le future monte',
    without: -12900,
    withHedgeAccounting: 0,
  ),
  TimingPeriod(
    label: 'Janvier : le stock est vendu',
    without: 12900,
    withHedgeAccounting: 0,
  ),
  TimingPeriod(label: 'Cumul', without: 0, withHedgeAccounting: 0),
];

/// Lesson 6: a desk's month from captured basis to contribution.
List<WaterfallStep> profitWaterfall(DeskMonth month) {
  final basis = month.tonnes * month.basisCaptured;
  final gross = basis + month.rolls + month.mtmBasis + month.mtmFlat;
  return [
    WaterfallStep('Base captée', basis),
    WaterfallStep('Rolls', month.rolls),
    WaterfallStep('MTM base', month.mtmBasis),
    WaterfallStep('MTM prix flat', month.mtmFlat),
    WaterfallStep('Marge brute', gross, isTotal: true),
    WaterfallStep('Logistique', -month.tonnes * month.logisticsPerTonne),
    WaterfallStep('Change', month.fx),
    WaterfallStep('Financement', month.financing),
    WaterfallStep('Frais généraux', month.overheads),
    WaterfallStep('Contribution', month.contribution, isTotal: true),
  ];
}

/// Lesson 6: from the budgeted contribution to the actual one. Effects that
/// are zero are left out.
List<WaterfallStep> bridgeWaterfall(DeskMonth budget, DeskMonth actual) => [
  WaterfallStep('Budget', budget.contribution, isTotal: true),
  for (final effect in marginBridge(budget, actual))
    if (effect.value != 0) WaterfallStep(effect.label, effect.value),
  WaterfallStep('Réel', actual.contribution, isTotal: true),
];
