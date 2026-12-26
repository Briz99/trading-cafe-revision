import 'package:meta/meta.dart';

/// One month of a coffee desk, in the shape of lesson 6's P&L.
@immutable
class DeskMonth {
  const new({
    required this.tonnes,
    required this.basisCaptured,
    required this.rolls,
    required this.mtmBasis,
    required this.mtmFlat,
    required this.fx,
    required this.financing,
    this.logisticsPerTonne = 90,
    this.overheads = -30000,
  });

  /// Lesson 6's budget: 53 000 USD of contribution.
  static const budget = DeskMonth(
    tonnes: 1100,
    basisCaptured: 190,
    rolls: -5000,
    mtmBasis: 0,
    mtmFlat: 0,
    fx: 0,
    financing: -22000,
  );

  /// Lesson 6's actual month: 23 500 USD of contribution.
  static const lessonActual = DeskMonth(
    tonnes: 1000,
    basisCaptured: 200,
    rolls: -12000,
    mtmBasis: -16000,
    mtmFlat: 3000,
    fx: -6500,
    financing: -25000,
  );

  final int tonnes;

  /// Basis sold minus basis bought, USD/t.
  final int basisCaptured;
  final int rolls;
  final int mtmBasis;
  final int mtmFlat;
  final int fx;
  final int financing;
  final int logisticsPerTonne;
  final int overheads;

  /// Margin per tonne after logistics.
  int get netMarginPerTonne => basisCaptured - logisticsPerTonne;

  int get contribution =>
      tonnes * netMarginPerTonne +
      rolls +
      mtmBasis +
      mtmFlat +
      fx +
      financing +
      overheads;

  DeskMonth copyWith({
    int? tonnes,
    int? basisCaptured,
    int? rolls,
    int? mtmBasis,
    int? mtmFlat,
    int? fx,
    int? financing,
  }) => DeskMonth(
    tonnes: tonnes ?? this.tonnes,
    basisCaptured: basisCaptured ?? this.basisCaptured,
    rolls: rolls ?? this.rolls,
    mtmBasis: mtmBasis ?? this.mtmBasis,
    mtmFlat: mtmFlat ?? this.mtmFlat,
    fx: fx ?? this.fx,
    financing: financing ?? this.financing,
    logisticsPerTonne: logisticsPerTonne,
    overheads: overheads,
  );
}

@immutable
class BridgeEffect {
  const new(this.label, this.value);

  final String label;
  final int value;
}

/// The effects that take [budget]'s contribution to [actual]'s, in the order
/// of lesson 6. They always add up to the whole gap. Pure.
List<BridgeEffect> marginBridge(DeskMonth budget, DeskMonth actual) => [
  BridgeEffect(
    'Volume',
    (actual.tonnes - budget.tonnes) * budget.netMarginPerTonne,
  ),
  BridgeEffect(
    'Base captée',
    (actual.basisCaptured - budget.basisCaptured) * actual.tonnes,
  ),
  BridgeEffect(
    'Logistique',
    (budget.logisticsPerTonne - actual.logisticsPerTonne) * actual.tonnes,
  ),
  BridgeEffect('Rolls', actual.rolls - budget.rolls),
  BridgeEffect('MTM base', actual.mtmBasis - budget.mtmBasis),
  BridgeEffect('MTM prix flat', actual.mtmFlat - budget.mtmFlat),
  BridgeEffect('Change', actual.fx - budget.fx),
  BridgeEffect('Financement', actual.financing - budget.financing),
  BridgeEffect('Frais généraux', actual.overheads - budget.overheads),
];
