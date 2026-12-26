import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/visuals/waterfall.dart';
import 'package:trading_cafe_revision/features/shared/result_colors.dart';

/// One horizontal bar per row, label and figure above it, all on the same
/// scale with a common zero line. Reads top to bottom, so it keeps working
/// with ten rows on a phone.
class BarRows extends StatelessWidget {
  const new({required this.bars, this.min, this.max, super.key});

  /// A waterfall: each change starts where the previous one ended.
  new waterfall(List<WaterfallStep> steps, {super.key})
    : bars = waterfallBars(steps),
      min = null,
      max = null;

  /// Independent signed values, each drawn from zero.
  new values(List<(String, int)> values, {this.min, this.max, super.key})
    : bars = [
        for (final (label, value) in values)
          WaterfallBar(label: label, start: 0, end: value, isTotal: false),
      ];

  final List<WaterfallBar> bars;

  /// Fixed scale, to keep bars comparable when the values change.
  final int? min;
  final int? max;

  @override
  Widget build(BuildContext context) {
    final values = [
      0,
      ?min,
      ?max,
      for (final bar in bars) ...[bar.start, bar.end],
    ];
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final bar in bars)
          MergeSemantics(
            child: _BarRow(bar: bar, low: low, high: high),
          ),
      ],
    );
  }
}

class _BarRow extends StatelessWidget {
  const new({required this.bar, required this.low, required this.high});

  final WaterfallBar bar;
  final int low;
  final int high;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = bar.isTotal ? bar.end : bar.change;
    final style = theme.textTheme.bodyMedium?.copyWith(
      fontWeight: bar.isTotal ? FontWeight.bold : null,
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(bar.label, style: style)),
              const SizedBox(width: 12),
              Text(formatSigned(value), style: style),
            ],
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 14,
            child: CustomPaint(
              painter: _BarPainter(
                start: bar.start,
                end: bar.end,
                low: low,
                high: high,
                color: bar.isTotal
                    ? theme.colorScheme.secondary
                    : resultColor(context, value),
                axis: theme.colorScheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  new({
    required this.start,
    required this.end,
    required this.low,
    required this.high,
    required this.color,
    required this.axis,
  });

  final int start;
  final int end;
  final int low;
  final int high;
  final Color color;
  final Color axis;

  @override
  void paint(Canvas canvas, Size size) {
    final span = high == low ? 1 : high - low;
    double x(int value) => 1 + (size.width - 2) * (value - low) / span;
    canvas
      ..drawRect(
        Rect.fromLTRB(
          x(math.min(start, end)),
          1,
          x(math.max(start, end)),
          size.height - 1,
        ),
        Paint()..color = color,
      )
      ..drawLine(
        Offset(x(0), -3),
        Offset(x(0), size.height + 3),
        Paint()
          ..color = axis
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.start != start ||
      old.end != end ||
      old.low != low ||
      old.high != high ||
      old.color != color ||
      old.axis != axis;
}
