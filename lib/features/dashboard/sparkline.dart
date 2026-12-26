import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The shape of a series, with its last point marked. The figures are
/// written next to it, so screen readers skip the drawing.
class Sparkline extends StatelessWidget {
  const new({required this.values, super.key});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: CustomPaint(
          painter: _SparklinePainter(
            values: values,
            color: colors.primary,
            zeroColor: colors.outlineVariant,
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  new({required this.values, required this.color, required this.zeroColor});

  final List<double> values;
  final Color color;
  final Color zeroColor;

  static const _margin = 5.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final low = values.reduce(math.min);
    final high = values.reduce(math.max);
    final span = high == low ? 1.0 : high - low;
    double yOf(double value) =>
        _margin + (size.height - 2 * _margin) * (1 - (value - low) / span);
    double xOf(int index) =>
        _margin + (size.width - 2 * _margin) * index / (values.length - 1);

    if (low < 0 && high > 0) {
      canvas.drawLine(
        Offset(0, yOf(0)),
        Offset(size.width, yOf(0)),
        Paint()..color = zeroColor,
      );
    }
    final path = Path()..moveTo(xOf(0), yOf(values.first));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(xOf(i), yOf(values[i]));
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      )
      ..drawCircle(
        Offset(xOf(values.length - 1), yOf(values.last)),
        4,
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.values != values || old.color != color || old.zeroColor != zeroColor;
}
