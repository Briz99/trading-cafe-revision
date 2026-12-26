import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';
import 'package:trading_cafe_revision/core/visuals/forward_curve.dart';
import 'package:trading_cafe_revision/features/shared/result_colors.dart';

enum _Shape {
  contango('Contango', 30),
  flat('Plate', 0),
  backwardation('Backwardation', -40);

  new(this.label, this.spread);

  final String label;
  final int spread;
}

/// The six robusta months as a curve, with the roll from the near month to
/// the next one drawn as an arrow and its result for each kind of hedge.
class ForwardCurveVisual extends StatefulWidget {
  const new({super.key});

  @override
  State<ForwardCurveVisual> createState() => _ForwardCurveVisualState();
}

class _ForwardCurveVisualState extends State<ForwardCurveVisual> {
  _Shape _shape = _Shape.backwardation;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final curve = forwardCurve(nearPrice: 2650, spread: _shape.spread);
    final spread = _shape.spread;
    final rollColor = resultColor(context, spread);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final shape in _Shape.values)
              ChoiceChip(
                label: Text(shape.label),
                selected: shape == _shape,
                showCheckmark: false,
                onSelected: (_) => setState(() => _shape = shape),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          label: spread == 0
              ? 'Courbe plate : toutes les échéances au même prix.'
              : '${_shape.label} : chaque échéance vaut '
                    '${formatSigned(spread)} USD par tonne de plus que la '
                    'précédente.',
          child: SizedBox(
            height: 180,
            child: CustomPaint(
              size: Size.infinite,
              painter: _CurvePainter(
                prices: [for (final point in curve) point.price],
                line: colors.secondary,
                roll: rollColor,
                axis: colors.outline,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final point in curve)
              Expanded(
                child: Text(
                  '${shortMonthName(point.month)}\n'
                  '${formatNumber(point.price)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          'Roll de janvier à mars, par tonne (la couleur suit le stock) :\n'
          '• stock couvert (short) : ${formatSigned(spread)} USD\n'
          '• vente à prix fixe (long) : ${formatSigned(-spread)} USD',
        ),
      ],
    );
  }
}

class _CurvePainter extends CustomPainter {
  new({
    required this.prices,
    required this.line,
    required this.roll,
    required this.axis,
  });

  final List<int> prices;
  final Color line;
  final Color roll;
  final Color axis;

  @override
  void paint(Canvas canvas, Size size) {
    final low = prices.reduce(math.min) - 60;
    final high = prices.reduce(math.max) + 60;
    final slot = size.width / prices.length;
    Offset at(int i) => Offset(
      slot * (i + 0.5),
      size.height * (1 - (prices[i] - low) / (high - low)),
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < prices.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (var i = 0; i < prices.length; i++) {
      canvas.drawCircle(
        at(i),
        i < 2 ? 6 : 4,
        Paint()..color = i < 2 ? roll : line,
      );
    }
    // Roll arrow, drawn above the first two points.
    final from = at(0) + const Offset(0, -22);
    final to = at(1) + const Offset(0, -22);
    final arrow = Paint()
      ..color = roll
      ..strokeWidth = 2.5;
    canvas.drawLine(from, to, arrow);
    final angle = (to - from).direction;
    for (final turn in [math.pi * 0.8, -math.pi * 0.8]) {
      canvas.drawLine(to, to + Offset.fromDirection(angle + turn, 10), arrow);
    }
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.prices.toString() != prices.toString() || old.roll != roll;
}
