import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/features/simulators/simulator_providers.dart';
import 'package:trading_cafe_revision/features/simulators/widgets/simulator_parts.dart';

class HedgeSimulatorScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final input = ref.watch(hedgeInputProvider);
    final result = ref.watch(hedgeResultProvider);
    final notifier = ref.read(hedgeInputProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Couverture d’un stock')),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(20),
        children: [
          const Text(
            'LDC achète un stock et vend autant de futures. Bouge le marché '
            'et regarde ce qui change vraiment.',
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
            label: 'Base à l’achat',
            value: input.basisAtPurchase,
            min: -300,
            max: 300,
            step: 10,
            unit: 'USD/t',
            signed: true,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(basisAtPurchase: v)),
          ),
          StepSlider(
            label: 'Variation du future',
            value: input.futuresMove,
            min: -800,
            max: 800,
            step: 10,
            unit: 'USD/t',
            signed: true,
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(futuresMove: v)),
          ),
          StepSlider(
            label: 'Variation de la base',
            value: input.basisMove,
            min: -200,
            max: 200,
            step: 10,
            unit: 'USD/t',
            signed: true,
            onChanged: (v) => notifier.update((s) => s.copyWith(basisMove: v)),
          ),
          const SizedBox(height: 8),
          ResultsCard(
            takeaway:
                'Le total vaut toujours la variation de base × le tonnage : '
                '${formatSigned(input.basisMove)} × '
                '${formatNumber(input.tonnes)} t. Le future n’y change rien.',
            children: [
              ResultRow(
                label: 'Prix d’achat',
                value: '${formatNumber(result.purchasePrice)} USD/t',
              ),
              ResultRow(
                label: 'Valeur actuelle',
                value: '${formatNumber(result.marketValue)} USD/t',
              ),
              const Divider(height: 24),
              ResultRow(
                label: 'Physique seul (sans couverture)',
                value: usd(result.physicalResult),
              ),
              ResultRow(
                label: 'Futures vendus',
                value: usd(result.futuresResult),
              ),
              ResultRow(
                label: 'Total couvert',
                value: usd(result.totalResult),
                emphasized: true,
              ),
            ],
          ),
          TextButton(
            onPressed: notifier.reset,
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
  }
}
