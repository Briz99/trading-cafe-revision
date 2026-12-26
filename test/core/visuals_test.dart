import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/core/simulators/bridge_simulation.dart';
import 'package:trading_cafe_revision/core/visuals/forward_curve.dart';
import 'package:trading_cafe_revision/core/visuals/result_stories.dart';
import 'package:trading_cafe_revision/core/visuals/waterfall.dart';

void main() {
  test('the basis staircase goes from −150 to +50 through each step', () {
    final bars = waterfallBars(basisStaircase);
    expect(
      [for (final b in bars) (b.start, b.end)],
      [(0, -150), (-150, -30), (-30, 50), (0, 50)],
    );
    expect(bars.last.isTotal, isTrue);
  });

  test('a waterfall total equals the sum of the changes before it', () {
    const steps = [
      WaterfallStep('a', 200),
      WaterfallStep('b', -90),
      WaterfallStep('c', -30),
      WaterfallStep('total', 80, isTotal: true),
    ];
    final bars = waterfallBars(steps);
    expect(bars[2].end, bars.last.end);
  });

  test('the forward curve follows the spread month after month', () {
    final curve = forwardCurve(nearPrice: 2650, spread: -40);
    expect(curve.map((p) => p.month), [1, 3, 5, 7, 9, 11]);
    expect(curve.map((p) => p.price), [2650, 2610, 2570, 2530, 2490, 2450]);
  });

  test('a hedged payoff only moves with the basis', () {
    for (var price = -500; price <= 500; price += 100) {
      final payoff = hedgedPayoff(priceMove: price, basisMove: -30);
      expect(payoff.physical + payoff.futures, payoff.total);
      expect(payoff.total, -30);
    }
  });

  test('the hedge week keeps the P&L at zero while cash moves', () {
    expect(hedgeWeek.map((d) => d.cash), [0, 8600, -12900]);
    expect(hedgeWeek.every((d) => d.profit == 0), isTrue);
  });

  test('the roll stages end on lesson 3 result', () {
    expect(rollStages.map((s) => s.total), [0, 0, 4000]);
  });

  test('hedge accounting changes the timing, not the total', () {
    final months = hedgeTiming.take(2);
    final total = hedgeTiming.last;
    expect(months.fold(0, (sum, p) => sum + p.without), total.without);
    expect(
      months.fold(0, (sum, p) => sum + p.withHedgeAccounting),
      total.withHedgeAccounting,
    );
  });

  test('both lesson 6 waterfalls reach their totals step by step', () {
    for (final steps in [
      profitWaterfall(DeskMonth.lessonActual),
      bridgeWaterfall(DeskMonth.budget, DeskMonth.lessonActual),
    ]) {
      final bars = waterfallBars(steps);
      for (var i = 1; i < bars.length; i++) {
        if (bars[i].isTotal) expect(bars[i].end, bars[i - 1].end);
      }
      expect(bars.last.end, 23500);
    }
  });
}
