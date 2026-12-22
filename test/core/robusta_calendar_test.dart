import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

void main() {
  test('hedges on the first contract month strictly after the operation', () {
    expect(hedgeMonthFor(4), 5, reason: 'vente fin avril : mai');
    expect(hedgeMonthFor(5), 7, reason: 'mai entre en livraison fin avril');
    expect(hedgeMonthFor(6), 7);
    expect(hedgeMonthFor(1), 3);
    expect(hedgeMonthFor(11), 1, reason: 'passe à janvier suivant');
    expect(hedgeMonthFor(12), 1);
  });

  test('always returns a robusta contract month', () {
    for (var month = 1; month <= 12; month++) {
      expect(robustaContractMonths, contains(hedgeMonthFor(month)));
    }
  });
}
