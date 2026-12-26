import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/visuals/forward_curve.dart';
import 'package:trading_cafe_revision/features/simulators/widgets/simulator_parts.dart';

/// Payoff per tonne of a hedged stock against the futures move: the stock
/// rises with the price, the sold futures fall, the sum stays at the basis
/// change. Two sliders: the price move and the basis move.
class HedgePayoffVisual extends StatefulWidget {
  const new({super.key});

  @override
  State<HedgePayoffVisual> createState() => _HedgePayoffVisualState();
}

class _HedgePayoffVisualState extends State<HedgePayoffVisual> {
  static const range = 500;
  int _priceMove = 200;
  int _basisMove = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final payoff = hedgedPayoff(priceMove: _priceMove, basisMove: _basisMove);
    final lines = [
      ('Stock (physique)', colors.tertiary),
      ('Futures vendus', colors.error),
      ('Total couvert', colors.primary),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label:
              'Pour une variation du future de ${formatSigned(_priceMove)} '
              'USD par tonne, le stock fait ${formatSigned(payoff.physical)}, '
              'les futures ${formatSigned(payoff.futures)} et le total '
              '${formatSigned(payoff.total)}.',
          child: SizedBox(
            height: 200,
            child: CustomPaint(
              painter: _PayoffPainter(
                priceMove: _priceMove,
                basisMove: _basisMove,
                colors: [for (final (_, color) in lines) color],
                axis: colors.outline,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final ((label, color), value) in [
          (lines[0], payoff.physical),
          (lines[1], payoff.futures),
          (lines[2], payoff.total),
        ])
          Row(
            children: [
              Container(width: 16, height: 3, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text(label)),
              Text(usdPerTonne(value)),
            ],
          ),
        const SizedBox(height: 8),
        StepSlider(
          label: 'Variation du future',
          value: _priceMove,
          min: -range,
          max: range,
          step: 10,
          unit: 'USD/t',
          signed: true,
          onChanged: (v) => setState(() => _priceMove = v),
        ),
        StepSlider(
          label: 'Variation de la base',
          value: _basisMove,
          min: -100,
          max: 100,
          step: 10,
          unit: 'USD/t',
          signed: true,
          onChanged: (v) => setState(() => _basisMove = v),
        ),
        const Text(
          'Le prix peut bouger autant qu’il veut : la ligne du total ne monte '
          'ou ne descend qu’avec la base.',
        ),
      ],
    );
  }
}

class _PayoffPainter extends CustomPainter {
  new({
    required this.priceMove,
    required this.basisMove,
    required this.colors,
    required this.axis,
  });

  final int priceMove;
  final int basisMove;
  final List<Color> colors;
  final Color axis;

  static const _xRange = 500.0;
  static const _yRange = 650.0;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double x, double y) => Offset(
      size.width * (x + _xRange) / (2 * _xRange),
      size.height * (1 - (y + _yRange) / (2 * _yRange)),
    );
    final axisPaint = Paint()
      ..color = axis
      ..strokeWidth = 1;
    canvas
      ..drawLine(at(-_xRange, 0), at(_xRange, 0), axisPaint)
      ..drawLine(at(0, -_yRange), at(0, _yRange), axisPaint);

    final b = basisMove.toDouble();
    final segments = [
      (at(-_xRange, -_xRange + b), at(_xRange, _xRange + b)),
      (at(-_xRange, _xRange), at(_xRange, -_xRange)),
      (at(-_xRange, b), at(_xRange, b)),
    ];
    for (final (i, (from, to)) in segments.indexed) {
      canvas.drawLine(
        from,
        to,
        Paint()
          ..color = colors[i]
          ..strokeWidth = i == 2 ? 3.5 : 2.5,
      );
    }
    final x = priceMove.toDouble();
    canvas.drawLine(
      at(x, -_yRange),
      at(x, _yRange),
      Paint()
        ..color = axis.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
    for (final (i, y) in [x + b, -x, b].indexed) {
      canvas.drawCircle(at(x, y), 5, Paint()..color = colors[i]);
    }
  }

  @override
  bool shouldRepaint(_PayoffPainter old) =>
      old.priceMove != priceMove || old.basisMove != basisMove;
}
