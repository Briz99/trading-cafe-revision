import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/exercises/number_input.dart';

/// A number typed the French way. Reports null while the text is not a
/// number. The text belongs to the person typing: a new [value] coming from
/// their own typing never rewrites it.
class NumberField extends StatefulWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    this.helper,
    this.isRequired = true,
    super.key,
  });

  final String label;
  final double? value;
  final String? helper;

  /// Whether an empty field is shown as an error.
  final bool isRequired;
  final Future<void> Function(double? value) onChanged;

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final _controller = TextEditingController(text: _text(widget.value));

  static String _text(double? value) {
    if (value == null) return '';
    final decimals = value == value.roundToDouble() ? 0 : 2;
    return formatNumber(
      value,
      decimals: decimals,
    ).replaceFirst(RegExp(r'(?<=,\d)0$'), '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(
      labelText: widget.label,
      helperText: widget.helper,
      helperMaxLines: 2,
      errorText: widget.value == null && widget.isRequired
          ? 'Entre un nombre'
          : null,
      border: const OutlineInputBorder(),
    ),
    onChanged: (text) async => await widget.onChanged(parseUserNumber(text)),
  );
}
