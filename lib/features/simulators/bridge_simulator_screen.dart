import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/simulators/bridge_simulation.dart';
import 'package:trading_cafe_revision/features/simulators/simulator_providers.dart';
import 'package:trading_cafe_revision/features/simulators/widgets/simulator_parts.dart';

final NotifierProvider<SimulatorInputNotifier<DeskMonth>, DeskMonth>
bridgeInputProvider =
    NotifierProvider.autoDispose<SimulatorInputNotifier<DeskMonth>, DeskMonth>(
      () => SimulatorInputNotifier(DeskMonth.lessonActual),
    );

final Provider<List<BridgeEffect>> bridgeEffectsProvider =
    Provider.autoDispose<List<BridgeEffect>>(
      (ref) => marginBridge(DeskMonth.budget, ref.watch(bridgeInputProvider)),
    );

class BridgeSimulatorScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actual = ref.watch(bridgeInputProvider);
    final effects = ref.watch(bridgeEffectsProvider);
    final notifier = ref.read(bridgeInputProvider.notifier);
    void edit(DeskMonth Function(DeskMonth) change) => notifier.update(change);
    return Scaffold(
      appBar: AppBar(title: const Text('Pont budget-réel')),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(20),
        children: [
          const Text(
            'Le budget de la leçon 6 est fixe. Change le réel du mois et '
            'regarde quel effet explique l’écart.',
          ),
          const SizedBox(height: 16),
          ResultsCard(
            children: [
              ResultRow(
                label: 'Contribution budgétée',
                value: usd(DeskMonth.budget.contribution),
              ),
              ResultRow(
                label: 'Contribution réelle',
                value: usd(actual.contribution),
              ),
              ResultRow(
                label: 'Écart',
                value: usd(actual.contribution - DeskMonth.budget.contribution),
                emphasized: true,
              ),
              const Divider(height: 24),
              _BridgeBars(effects: effects),
            ],
          ),
          const SizedBox(height: 16),
          StepSlider(
            label: 'Volume vendu (budget 1 100 t)',
            value: actual.tonnes,
            min: 600,
            max: 1600,
            step: 50,
            unit: 't',
            onChanged: (v) => edit((s) => s.copyWith(tonnes: v)),
          ),
          StepSlider(
            label: 'Base captée (budget 190)',
            value: actual.basisCaptured,
            min: 120,
            max: 260,
            step: 5,
            unit: 'USD/t',
            onChanged: (v) => edit((s) => s.copyWith(basisCaptured: v)),
          ),
          for (final (label, value, apply)
              in <(String, int, DeskMonth Function(DeskMonth, int))>[
                (
                  'Rolls (budget −5 000)',
                  actual.rolls,
                  (s, v) => s.copyWith(rolls: v),
                ),
                (
                  'MTM base',
                  actual.mtmBasis,
                  (s, v) => s.copyWith(mtmBasis: v),
                ),
                (
                  'MTM prix flat',
                  actual.mtmFlat,
                  (s, v) => s.copyWith(mtmFlat: v),
                ),
                ('Change', actual.fx, (s, v) => s.copyWith(fx: v)),
                (
                  'Financement (budget −22 000)',
                  actual.financing,
                  (s, v) => s.copyWith(financing: v),
                ),
              ])
            StepSlider(
              label: label,
              value: value,
              min: -60000,
              max: 60000,
              step: 500,
              unit: 'USD',
              signed: true,
              onChanged: (v) => edit((s) => apply(s, v)),
            ),
          TextButton(
            onPressed: notifier.reset,
            child: const Text('Revenir au mois de la leçon'),
          ),
        ],
      ),
    );
  }
}

/// One signed horizontal bar per effect, scaled to the largest.
class _BridgeBars extends StatelessWidget {
  const new({required this.effects});

  final List<BridgeEffect> effects;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final largest = effects.fold(1, (max, e) {
      final size = e.value.abs();
      return size > max ? size : max;
    });
    return Column(
      children: [
        for (final effect in effects)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(width: 110, child: Text(effect.label)),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: (effect.value.abs() / largest).clamp(
                        0.02,
                        1,
                      ),
                      child: Container(
                        height: 14,
                        color: effect.value < 0 ? colors.error : colors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 96,
                  child: Text(usd(effect.value), textAlign: TextAlign.end),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
