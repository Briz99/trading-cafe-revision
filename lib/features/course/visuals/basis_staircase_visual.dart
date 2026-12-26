import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/visuals/waterfall.dart';

/// Lesson 2's staircase: basis bought, logistics, margin, basis sold.
class BasisStaircaseVisual extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      WaterfallChart(
        steps: basisStaircase,
        zeroLabel: 'Future (base 0)',
        unit: 'USD/t',
        semanticsLabel:
            'Base achetée moins 150, plus 120 de logistique et financement, '
            'plus 80 de marge : base vendue plus 50.',
      ),
      SizedBox(height: 8),
      Text(
        'Couvert, le négociant ne gagne pas sur le prix : il gagne l’écart '
        'entre la base vendue et la base achetée, moins ses coûts.',
      ),
    ],
  );
}

/// Floating bars for changes, solid bars for totals, a zero line, and each
/// bar's value. Reused by later visuals (P&L, budget bridge).
class WaterfallChart extends StatelessWidget {
  const new({
    required this.steps,
    required this.semanticsLabel,
    this.zeroLabel = '0',
    this.unit = '',
    this.height = 220,
    super.key,
  });

  final List<WaterfallStep> steps;
  final String semanticsLabel;
  final String zeroLabel;
  final String unit;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bars = waterfallBars(steps);
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Semantics(
          label: semanticsLabel,
          child: SizedBox(
            height: height,
            child: CustomPaint(
              size: Size.infinite,
              painter: _WaterfallPainter(
                bars: bars,
                up: colors.primary,
                down: colors.error,
                total: colors.secondary,
                axis: colors.outline,
                text: colors.onSurface,
                zeroLabel: zeroLabel,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final bar in bars)
              Expanded(
                child: Text(
                  '${bar.label}\n'
                  '${formatSigned(bar.isTotal ? bar.end : bar.change)}'
                  '${unit.isEmpty ? '' : ' $unit'}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _WaterfallPainter extends CustomPainter {
  new({
    required this.bars,
    required this.up,
    required this.down,
    required this.total,
    required this.axis,
    required this.text,
    required this.zeroLabel,
  });

  final List<WaterfallBar> bars;
  final Color up;
  final Color down;
  final Color total;
  final Color axis;
  final Color text;
  final String zeroLabel;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final values = [
      0,
      for (final b in bars) ...[b.start, b.end],
    ];
    final low = values.reduce(math.min).toDouble();
    final high = values.reduce(math.max).toDouble();
    final span = high == low ? 1.0 : high - low;
    double y(num value) =>
        size.height * 0.92 * (1 - (value - low) / span) + size.height * 0.04;
    final slot = size.width / bars.length;

    canvas.drawLine(
      Offset(0, y(0)),
      Offset(size.width, y(0)),
      Paint()
        ..color = axis
        ..strokeWidth = 1,
    );
    final label = TextPainter(
      text: TextSpan(
        text: zeroLabel,
        style: TextStyle(color: axis, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(2, y(0) - label.height - 2));

    for (final (i, bar) in bars.indexed) {
      final color = bar.isTotal
          ? total
          : bar.change >= 0
          ? up
          : down;
      final rect = Rect.fromLTRB(
        slot * i + slot * 0.18,
        y(math.max(bar.start, bar.end)),
        slot * (i + 1) - slot * 0.18,
        y(math.min(bar.start, bar.end)),
      );
      canvas.drawRect(rect, Paint()..color = color);
      if (i < bars.length - 1 && !bars[i + 1].isTotal) {
        canvas.drawLine(
          Offset(rect.right, y(bar.end)),
          Offset(slot * (i + 1) + slot * 0.18, y(bar.end)),
          Paint()
            ..color = axis
            ..strokeWidth = 1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WaterfallPainter old) => old.bars != bars;
}
