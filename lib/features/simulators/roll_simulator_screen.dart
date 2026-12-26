import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/simulators/roll_simulation.dart';
import 'package:trading_cafe_revision/features/simulators/simulator_providers.dart';
import 'package:trading_cafe_revision/features/simulators/widgets/simulator_parts.dart';

class RollSimulatorScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final input = ref.watch(rollInputProvider);
    final result = ref.watch(rollResultProvider);
    final notifier = ref.read(rollInputProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Rouler une couverture')),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(20),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Stock (short)')),
              ButtonSegment(value: false, label: Text('Vente fixe (long)')),
            ],
            selected: {input.shortHedge},
            onSelectionChanged: (selection) =>
                notifier.update((s) => s.copyWith(shortHedge: selection.first)),
          ),
          const SizedBox(height: 16),
          StepSlider(
            label: 'Tonnage',
            value: input.tonnes,
            min: 10,
            max: 500,
            step: 10,
            unit: 't',
            onChanged: (v) => notifier.update((s) => s.copyWith(tonnes: v)),
          ),
          StepSlider(
            label: 'Écart lointaine − proche',
            value: input.spread,
            min: -150,
            max: 150,
            step: 5,
            unit: 'USD/t',
            signed: true,
            onChanged: (v) => notifier.update((s) => s.copyWith(spread: v)),
          ),
          if (input.shortHedge)
            StepSlider(
              label: 'Base achetée sur la proche',
              value: input.boughtBasisOnNear,
              min: -300,
              max: 300,
              step: 10,
              unit: 'USD/t',
              signed: true,
              onChanged: (v) =>
                  notifier.update((s) => s.copyWith(boughtBasisOnNear: v)),
            ),
          const SizedBox(height: 8),
          _RollResults(input: input, result: result),
        ],
      ),
    );
  }
}

class _RollResults extends StatelessWidget {
  const new({required this.input, required this.result});

  final RollSimulationInput input;
  final RollSimulationResult result;

  @override
  Widget build(BuildContext context) {
    final shape = switch (result.shape) {
      CurveShape.contango => 'Contango',
      CurveShape.backwardation => 'Backwardation',
      CurveShape.flat => 'Plate',
    };
    final operations = input.shortHedge
        ? 'Racheter la proche à ${formatNumber(input.nearPrice)}, vendre la '
              'lointaine à ${formatNumber(input.farPrice)}'
        : 'Vendre la proche à ${formatNumber(input.nearPrice)}, racheter la '
              'lointaine à ${formatNumber(input.farPrice)}';
    final verdict = result.rollPerTonne > 0
        ? 'Le roll rapporte'
        : result.rollPerTonne < 0
        ? 'Le roll coûte'
        : 'Le roll est neutre';
    return ResultsCard(
      takeaway:
          '$verdict : en contango, il rapporte à un stock couvert et coûte '
          'à une couverture long ; en backwardation, c’est l’inverse.',
      children: [
        ResultRow(label: 'Forme de la courbe', value: shape),
        const SizedBox(height: 4),
        Text(operations),
        const Divider(height: 24),
        ResultRow(
          label: 'Résultat par tonne',
          value: usdPerTonne(result.rollPerTonne),
        ),
        ResultRow(
          label: 'Résultat du roll',
          value: usd(result.rollTotal),
          emphasized: true,
        ),
        if (input.shortHedge)
          ResultRow(
            label: 'Base achetée, réexprimée sur la lointaine',
            value: usdPerTonne(result.boughtBasisOnFar),
          ),
      ],
    );
  }
}
