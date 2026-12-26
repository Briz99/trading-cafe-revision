import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/exercises/random_source.dart';

/// A futures hedge over several trading days: the futures settle in cash
/// every day, the physical only when it is sold.
@immutable
class MarginSimulationInput {
  const new({
    this.lots = 30,
    this.openPrice = 2650,
    this.shortHedge = true,
    this.maxDailyMove = 80,
    this.days = 10,
    this.seed = 1,
  });

  final int lots;
  final int openPrice;

  /// True: short futures covering a stock. False: long futures covering a
  /// fixed-price sale.
  final bool shortHedge;

  /// Largest daily price change, USD/t.
  final int maxDailyMove;
  final int days;

  /// Seed of the price path: a new seed draws a new scenario.
  final int seed;

  int get tonnes => lots * 10;

  MarginSimulationInput copyWith({
    int? lots,
    int? openPrice,
    bool? shortHedge,
    int? maxDailyMove,
    int? days,
    int? seed,
  }) => MarginSimulationInput(
    lots: lots ?? this.lots,
    openPrice: openPrice ?? this.openPrice,
    shortHedge: shortHedge ?? this.shortHedge,
    maxDailyMove: maxDailyMove ?? this.maxDailyMove,
    days: days ?? this.days,
    seed: seed ?? this.seed,
  );
}

@immutable
class MarginSimulationResult {
  const new({
    required this.settlements,
    required this.dailyMargins,
    required this.cumulativeCash,
    required this.physicalMtm,
  });

  /// Settlement price per day; index 0 is the opening price.
  final List<int> settlements;

  /// Variation margin per day (index 0 is day 1), USD: + received, − paid.
  final List<int> dailyMargins;

  /// Cash position from margins, day 0 to the last day, USD.
  final List<int> cumulativeCash;

  /// Unrealised result of the physical, day 0 to the last day, USD.
  final List<int> physicalMtm;

  /// Lowest cash point and the day it happens.
  ({int day, int cash}) get worstCash {
    var worst = (day: 0, cash: cumulativeCash.first);
    for (final (day, cash) in cumulativeCash.indexed) {
      if (cash < worst.cash) worst = (day: day, cash: cash);
    }
    return worst;
  }
}

/// Pure and total: the same input always draws the same path. The basis is
/// held constant, so the hedged P&L stays at zero while cash moves.
MarginSimulationResult simulateMargins(MarginSimulationInput input) {
  final random = RandomSource(input.seed);
  final settlements = <int>[input.openPrice];
  for (var day = 0; day < input.days; day++) {
    final move = random.intStep(
      -input.maxDailyMove,
      input.maxDailyMove,
      step: 5,
    );
    settlements.add(settlements.last + move);
  }
  final futuresSign = input.shortHedge ? -1 : 1;
  final dailyMargins = [
    for (var day = 1; day < settlements.length; day++)
      futuresSign * (settlements[day] - settlements[day - 1]) * input.tonnes,
  ];
  final cumulativeCash = [0];
  for (final margin in dailyMargins) {
    cumulativeCash.add(cumulativeCash.last + margin);
  }
  return MarginSimulationResult(
    settlements: settlements,
    dailyMargins: dailyMargins,
    cumulativeCash: cumulativeCash,
    physicalMtm: [for (final cash in cumulativeCash) -cash],
  );
}
