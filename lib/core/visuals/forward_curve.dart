import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// Prices of the six robusta months from [nearPrice], each month [spread]
/// above the previous one (positive: contango, negative: backwardation).
List<({int month, int price})> forwardCurve({
  required int nearPrice,
  required int spread,
  int firstMonthIndex = 0,
}) => [
  for (var i = 0; i < robustaContractMonths.length; i++)
    (
      month:
          robustaContractMonths[(firstMonthIndex + i) %
              robustaContractMonths.length],
      price: nearPrice + spread * i,
    ),
];

/// Price change on the futures of a hedge's payoff: the physical follows
/// the market, the hedge moves the other way, the sum is the basis change.
({int physical, int futures, int total}) hedgedPayoff({
  required int priceMove,
  required int basisMove,
}) => (physical: priceMove + basisMove, futures: -priceMove, total: basisMove);
