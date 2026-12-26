import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';

/// A slider over whole values on a grid of [step], with its value shown.
class StepSlider extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.unit = '',
    this.signed = false,
    super.key,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final String unit;

  /// Shows a `+` on positive values (for moves and bases).
  final bool signed;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final shown = signed ? formatSigned(value) : formatNumber(value);
    final text = unit.isEmpty ? shown : '$shown $unit';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(flex: 3, child: Text(label)),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Text(
                text,
                style: Theme.of(context).textTheme.titleSmall,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: (max - min) ~/ step,
          label: text,
          semanticFormatterCallback: (_) => text,
          onChanged: (raw) => onChanged(raw.round()),
        ),
      ],
    );
  }
}

/// One computed figure. [emphasized] marks the figure the simulator is
/// about.
class ResultRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.emphasized = false,
    super.key,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final style = emphasized ? text.titleMedium : text.bodyLarge;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(label, style: style)),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(value, style: style, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

/// The card holding a simulator's results.
class ResultsCard extends StatelessWidget {
  const new({required this.children, this.takeaway, super.key});

  final List<Widget> children;

  /// One sentence saying what the figures show.
  final String? takeaway;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...children,
          if (takeaway != null) ...[const Divider(height: 24), Text(takeaway!)],
        ],
      ),
    ),
  );
}

String usd(int value) => '${formatSigned(value)} USD';

String usdPerTonne(int value) => '${formatSigned(value)} USD/t';
