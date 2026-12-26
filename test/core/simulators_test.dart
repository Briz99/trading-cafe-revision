import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/simulators/hedge_simulation.dart';
import 'package:trading_cafe_revision/core/simulators/margin_simulation.dart';
import 'package:trading_cafe_revision/core/simulators/roll_simulation.dart';

void main() {
  group('hedge', () {
    test('matches lesson 4: futures up 129, basis unchanged', () {
      final result = simulateHedge(
        const HedgeSimulationInput(futuresMove: 129),
      );
      expect(result.purchasePrice, 2500);
      expect(result.physicalResult, 12900);
      expect(result.futuresResult, -12900);
      expect(result.totalResult, 0);
    });

    test('the hedged total is always basis change times tonnage', () {
      for (var futures = -800; futures <= 800; futures += 160) {
        for (var basis = -200; basis <= 200; basis += 40) {
          final result = simulateHedge(
            HedgeSimulationInput(
              tonnes: 70,
              futuresMove: futures,
              basisMove: basis,
            ),
          );
          expect(result.totalResult, basis * 70);
        }
      }
    });
  });

  group('roll', () {
    test('matches lesson 3: backwardation of 40 on 100 t of stock', () {
      final result = simulateRoll(const RollSimulationInput());
      expect(result.shape, CurveShape.backwardation);
      expect(result.rollTotal, -4000);
      expect(result.boughtBasisOnFar, -110);
    });

    test('a long hedge rolled in contango pays the spread', () {
      final result = simulateRoll(
        const RollSimulationInput(tonnes: 50, spread: 25, shortHedge: false),
      );
      expect(result.shape, CurveShape.contango);
      expect(result.rollTotal, -1250);
    });

    test('a flat curve costs nothing', () {
      final result = simulateRoll(const RollSimulationInput(spread: 0));
      expect(result.shape, CurveShape.flat);
      expect(result.rollTotal, 0);
    });
  });

  group('margins', () {
    test('the same seed draws the same path', () {
      final a = simulateMargins(const MarginSimulationInput(seed: 7));
      final b = simulateMargins(const MarginSimulationInput(seed: 7));
      expect(a.settlements, b.settlements);
    });

    test('cash adds up the daily margins and mirrors the physical', () {
      for (var seed = 0; seed < 50; seed++) {
        for (final short in [true, false]) {
          final input = MarginSimulationInput(seed: seed, shortHedge: short);
          final result = simulateMargins(input);
          expect(result.settlements, hasLength(input.days + 1));
          expect(
            result.cumulativeCash.last,
            result.dailyMargins.reduce((a, b) => a + b),
          );
          final sign = short ? -1 : 1;
          expect(
            result.cumulativeCash.last,
            sign * (result.settlements.last - input.openPrice) * input.tonnes,
          );
          for (final (day, cash) in result.cumulativeCash.indexed) {
            expect(cash + result.physicalMtm[day], 0);
          }
          expect(
            result.worstCash.cash,
            result.cumulativeCash.reduce((a, b) => a < b ? a : b),
          );
        }
      }
    });
  });
}
