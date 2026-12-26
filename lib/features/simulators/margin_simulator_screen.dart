import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/simulators/margin_simulation.dart';
import 'package:trading_cafe_revision/features/simulators/simulator_providers.dart';
import 'package:trading_cafe_revision/features/simulators/widgets/line_chart.dart';
import 'package:trading_cafe_revision/features/simulators/widgets/simulator_parts.dart';

class MarginSimulatorScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final input = ref.watch(marginInputProvider);
    final result = ref.watch(marginResultProvider);
    final notifier = ref.read(marginInputProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Appels de marge')),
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
            label: 'Lots couverts',
            value: input.lots,
            min: 1,
            max: 300,
            unit: 'lots',
            onChanged: (v) => notifier.update((s) => s.copyWith(lots: v)),
          ),
          StepSlider(
            label: 'Mouvement quotidien maximal',
            value: input.maxDailyMove,
            min: 10,
            max: 200,
            step: 10,
            unit: 'USD/t',
            onChanged: (v) =>
                notifier.update((s) => s.copyWith(maxDailyMove: v)),
          ),
          OutlinedButton.icon(
            onPressed: () =>
                notifier.update((s) => s.copyWith(seed: s.seed + 1)),
            icon: const Icon(Icons.casino_outlined),
            label: const Text('Nouveau scénario de prix'),
          ),
          const SizedBox(height: 16),
          _MarginChart(result: result),
          const SizedBox(height: 16),
          _MarginResults(input: input, result: result),
        ],
      ),
    );
  }
}

class _MarginChart extends StatelessWidget {
  const new({required this.result});

  final MarginSimulationResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LineChart(
      height: 220,
      semanticsLabel:
          'Trésorerie des appels de marge et résultat du physique sur '
          '${result.dailyMargins.length} jours. Le P&L couvert reste à zéro.',
      series: [
        ChartSeries(
          label: 'Trésorerie (appels de marge)',
          values: result.cumulativeCash,
          color: colors.error,
        ),
        ChartSeries(
          label: 'Physique latent',
          values: result.physicalMtm,
          color: colors.tertiary,
        ),
        ChartSeries(
          label: 'P&L couvert',
          values: [for (final _ in result.cumulativeCash) 0],
          color: colors.primary,
        ),
      ],
    );
  }
}

class _MarginResults extends StatelessWidget {
  const new({required this.input, required this.result});

  final MarginSimulationInput input;
  final MarginSimulationResult result;

  @override
  Widget build(BuildContext context) {
    final worst = result.worstCash;
    final last = result.settlements.last;
    return ResultsCard(
      takeaway:
          'Le P&L couvert ne bouge pas, mais les futures se règlent en cash '
          'chaque jour alors que le physique ne s’encaisse qu’à la vente. '
          'C’est le trou de trésorerie à financer.',
      children: [
        ResultRow(
          label: 'Prix : ouverture → dernier jour',
          value:
              '${formatNumber(input.openPrice)} → ${formatNumber(last)} '
              'USD/t',
        ),
        ResultRow(
          label: 'Pire trésorerie (jour ${worst.day})',
          value: usd(worst.cash),
          emphasized: true,
        ),
        ResultRow(
          label: 'Trésorerie au dernier jour',
          value: usd(result.cumulativeCash.last),
        ),
        ResultRow(
          label: 'Physique latent au dernier jour',
          value: usd(result.physicalMtm.last),
        ),
        const ResultRow(label: 'P&L couvert', value: '0 USD'),
      ],
    );
  }
}
