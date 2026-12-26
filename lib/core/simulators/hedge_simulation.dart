import 'package:meta/meta.dart';

/// A stock bought at "futures + basis", hedged by selling the same tonnage
/// of futures, then marked when futures and basis have moved.
@immutable
class HedgeSimulationInput {
  const new({
    this.tonnes = 100,
    this.futuresAtPurchase = 2650,
    this.basisAtPurchase = -150,
    this.futuresMove = 0,
    this.basisMove = 0,
  });

  final int tonnes;
  final int futuresAtPurchase;
  final int basisAtPurchase;

  /// Change of the hedge month price since the purchase, in USD/t.
  final int futuresMove;

  /// Change of the market basis since the purchase, in USD/t.
  final int basisMove;

  HedgeSimulationInput copyWith({
    int? tonnes,
    int? futuresAtPurchase,
    int? basisAtPurchase,
    int? futuresMove,
    int? basisMove,
  }) => HedgeSimulationInput(
    tonnes: tonnes ?? this.tonnes,
    futuresAtPurchase: futuresAtPurchase ?? this.futuresAtPurchase,
    basisAtPurchase: basisAtPurchase ?? this.basisAtPurchase,
    futuresMove: futuresMove ?? this.futuresMove,
    basisMove: basisMove ?? this.basisMove,
  );
}

@immutable
class HedgeSimulationResult {
  const new({
    required this.purchasePrice,
    required this.marketValue,
    required this.physicalResult,
    required this.futuresResult,
  });

  /// USD/t.
  final int purchasePrice;

  /// Current value of the stock, USD/t.
  final int marketValue;

  /// Result of the stock alone, USD: what an unhedged trader would make.
  final int physicalResult;

  /// Result of the short futures, USD.
  final int futuresResult;

  /// Hedged result, USD: always the basis change times the tonnage.
  int get totalResult => physicalResult + futuresResult;
}

/// Pure and total.
HedgeSimulationResult simulateHedge(HedgeSimulationInput input) {
  final purchasePrice = input.futuresAtPurchase + input.basisAtPurchase;
  final marketValue = purchasePrice + input.futuresMove + input.basisMove;
  return HedgeSimulationResult(
    purchasePrice: purchasePrice,
    marketValue: marketValue,
    physicalResult: (marketValue - purchasePrice) * input.tonnes,
    futuresResult: -input.futuresMove * input.tonnes,
  );
}
