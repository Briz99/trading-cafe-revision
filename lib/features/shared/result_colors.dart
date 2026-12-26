import 'package:material_ui/material_ui.dart';

/// Green for a gain, red for a loss, readable on light and dark surfaces.
/// Always shown next to a signed figure, never alone.
Color gainColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF7FD69A)
    : const Color(0xFF1E7A3C);

Color lossColor(BuildContext context) => Theme.of(context).colorScheme.error;

/// Colour of a signed result; zero stays neutral.
Color resultColor(BuildContext context, int value) => value > 0
    ? gainColor(context)
    : value < 0
    ? lossColor(context)
    : Theme.of(context).colorScheme.outline;
