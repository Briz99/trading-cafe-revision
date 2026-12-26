import 'package:meta/meta.dart';

enum CurveShape { contango, backwardation, flat }

/// Rolling a hedge from the near month to the next one.
@immutable
class RollSimulationInput {
  const new({
    this.tonnes = 100,
    this.nearPrice = 2650,
    this.spread = -40,
    this.shortHedge = true,
    this.boughtBasisOnNear = -150,
  });

  final int tonnes;
  final int nearPrice;

  /// Far month minus near month, USD/t: positive is contango.
  final int spread;

  /// True: stock hedged by selling futures. False: fixed-price sale hedged
  /// by buying futures.
  final bool shortHedge;

  /// For a stock: purchase price minus the near month at purchase.
  final int boughtBasisOnNear;

  int get farPrice => nearPrice + spread;

  RollSimulationInput copyWith({
    int? tonnes,
    int? nearPrice,
    int? spread,
    bool? shortHedge,
    int? boughtBasisOnNear,
  }) => RollSimulationInput(
    tonnes: tonnes ?? this.tonnes,
    nearPrice: nearPrice ?? this.nearPrice,
    spread: spread ?? this.spread,
    shortHedge: shortHedge ?? this.shortHedge,
    boughtBasisOnNear: boughtBasisOnNear ?? this.boughtBasisOnNear,
  );
}

@immutable
class RollSimulationResult {
  const new({
    required this.shape,
    required this.rollPerTonne,
    required this.rollTotal,
    required this.boughtBasisOnFar,
  });

  final CurveShape shape;

  /// Positive: the roll earns. Negative: it costs.
  final int rollPerTonne;
  final int rollTotal;

  /// For a stock, its purchase basis re-expressed on the far month.
  final int boughtBasisOnFar;
}

/// Pure and total.
RollSimulationResult simulateRoll(RollSimulationInput input) {
  final spread = input.spread;
  final shape = spread > 0
      ? CurveShape.contango
      : spread < 0
      ? CurveShape.backwardation
      : CurveShape.flat;
  // Short hedge: buy back near, sell far. Long hedge: the reverse.
  final rollPerTonne = input.shortHedge ? spread : -spread;
  return RollSimulationResult(
    shape: shape,
    rollPerTonne: rollPerTonne,
    rollTotal: rollPerTonne * input.tonnes,
    boughtBasisOnFar: input.boughtBasisOnNear - spread,
  );
}
