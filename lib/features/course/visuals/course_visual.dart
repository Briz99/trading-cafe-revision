import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/course/visuals/basis_staircase_visual.dart';
import 'package:trading_cafe_revision/features/course/visuals/delivery_calendar_visual.dart';
import 'package:trading_cafe_revision/features/course/visuals/forward_curve_visual.dart';
import 'package:trading_cafe_revision/features/course/visuals/hedge_payoff_visual.dart';

/// Matches a lesson line such as `[[visuel:gains]]`.
final visualMarker = RegExp(r'^\[\[visuel:([a-z-]+)\]\]$');

/// The illustration named by a course marker, framed as a card. An unknown
/// name shows nothing, so a typo in a lesson file never breaks the page.
class CourseVisual extends StatelessWidget {
  const new({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final (title, body) = switch (name) {
      'gains' => (
        'Une couverture, deux pentes qui s’annulent',
        const HedgePayoffVisual(),
      ),
      'calendrier' => (
        'Quelle échéance pour ma vente ?',
        const DeliveryCalendarVisual(),
      ),
      'escalier-base' => (
        'De Kampala à Hambourg',
        const BasisStaircaseVisual(),
      ),
      'courbe' => ('Contango ou backwardation', const ForwardCurveVisual()),
      _ => (null, null),
    };
    if (title == null || body == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4, bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 12),
              body,
            ],
          ),
        ),
      ),
    );
  }
}
