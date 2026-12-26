import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

@immutable
class ChartSeries {
  const new({required this.label, required this.values, required this.color});

  final String label;
  final List<int> values;
  final Color color;
}

/// A small multi-line chart with a zero line and a legend. Every series has
/// the same number of points, one per day.
class LineChart extends StatelessWidget {
  const new({
    required this.series,
    required this.semanticsLabel,
    this.height = 200,
    super.key,
  });

  final List<ChartSeries> series;
  final String semanticsLabel;
  final double height;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        label: semanticsLabel,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _LineChartPainter(
              series: series,
              axisColor: Theme.of(context).colorScheme.outline,
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          for (final line in series)
            _LegendItem(label: line.label, color: line.color),
        ],
      ),
    ],
  );
}

class _LegendItem extends StatelessWidget {
  const new({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 16, height: 3, color: color),
      const SizedBox(width: 6),
      Flexible(
        child: Text(label, style: Theme.of(context).textTheme.bodySmall),
      ),
    ],
  );
}

class _LineChartPainter extends CustomPainter {
  new({required this.series, required this.axisColor});

  final List<ChartSeries> series;
  final Color axisColor;

  @override
  void paint(Canvas canvas, Size size) {
    final all = [for (final line in series) ...line.values, 0];
    final low = all.reduce(math.min).toDouble();
    final high = all.reduce(math.max).toDouble();
    final span = high == low ? 1.0 : high - low;
    final points = series.isEmpty ? 0 : series.first.values.length;
    if (points < 2) return;

    Offset at(int index, int value) => Offset(
      size.width * index / (points - 1),
      size.height * (1 - (value - low) / span),
    );

    canvas.drawLine(
      at(0, 0),
      at(points - 1, 0),
      Paint()
        ..color = axisColor
        ..strokeWidth = 1,
    );
    for (final line in series) {
      final path = Path()
        ..moveTo(at(0, line.values[0]).dx, at(0, line.values[0]).dy);
      for (var i = 1; i < line.values.length; i++) {
        final point = at(i, line.values[i]);
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = line.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..isAntiAlias = true,
      );
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter old) =>
      old.series != series || old.axisColor != axisColor;
}
