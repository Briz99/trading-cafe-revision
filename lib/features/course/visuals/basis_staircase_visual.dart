import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/visuals/waterfall.dart';
import 'package:trading_cafe_revision/features/shared/bar_rows.dart';

/// Lesson 2's staircase: basis bought, logistics, margin, basis sold.
class BasisStaircaseVisual extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('En USD/t. Le trait vertical est le prix du future (base 0).'),
      const SizedBox(height: 10),
      BarRows.waterfall(basisStaircase),
      const SizedBox(height: 4),
      const Text(
        'Couvert, le négociant ne gagne pas sur le prix : il gagne l’écart '
        'entre la base vendue et la base achetée, moins ses coûts.',
      ),
    ],
  );
}
