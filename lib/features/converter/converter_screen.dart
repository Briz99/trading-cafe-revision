import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/market/coffee_converter.dart';
import 'package:trading_cafe_revision/core/market/market_day.dart';
import 'package:trading_cafe_revision/features/converter/converter_notifier.dart';
import 'package:trading_cafe_revision/features/converter/number_field.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';
import 'package:trading_cafe_revision/features/simulators/widgets/simulator_parts.dart';

/// Converts a coffee price between UGX/kg, USD/t and cts/lb, and between
/// kiboko and FAQ. Works offline with the last saved rates.
class ConverterScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Convertisseur café')),
    body: switch (ref.watch(converterProvider)) {
      AsyncData(:final value) => _ConverterView(input: value),
      AsyncError() => RetryView(
        onRetry: () => ref.invalidate(converterProvider),
      ),
      _ => const LoadingView(),
    },
  );
}

class _ConverterView extends ConsumerWidget {
  const new({required this.input});

  final ConverterInput input;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(converterProvider.notifier);
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<CoffeeStage>(
            segments: [
              for (final stage in CoffeeStage.values)
                ButtonSegment(value: stage, label: Text(stage.label)),
            ],
            selected: {input.stage},
            onSelectionChanged: (choice) async =>
                await notifier.change((s) => s.copyWith(stage: choice.first)),
          ),
          const SizedBox(height: 8),
          SegmentedButton<PriceUnit>(
            segments: [
              for (final unit in PriceUnit.values)
                ButtonSegment(value: unit, label: Text(unit.label)),
            ],
            selected: {input.unit},
            onSelectionChanged: (choice) async =>
                await notifier.change((s) => s.copyWith(unit: choice.first)),
          ),
          const SizedBox(height: 16),
          NumberField(
            label: 'Prix du ${input.stage.label} en ${input.unit.label}',
            value: input.amount,
            onChanged: (v) async =>
                await notifier.change((s) => s.copyWith(amount: (v,))),
          ),
          const SizedBox(height: 16),
          _ConversionCard(result: ref.watch(converterResultProvider)),
          const SizedBox(height: 24),
          Text('Cours et hypothèses', style: text.titleMedium),
          const SizedBox(height: 12),
          NumberField(
            label: 'UGX pour 1 USD',
            value: input.ugxPerUsd,
            helper: 'Cours du ${formatMarketDay(input.ugxPerUsdDay)}',
            onChanged: notifier.setExchangeRate,
          ),
          const SizedBox(height: 12),
          NumberField(
            label: 'Future robusta Londres, USD/t',
            value: input.futureUsdPerTonne,
            helper: 'Cours du ${formatMarketDay(input.futureDay)}',
            isRequired: false,
            onChanged: notifier.setFuture,
          ),
          const SizedBox(height: 12),
          NumberField(
            label: 'Rendement kiboko vers FAQ, %',
            value: input.yieldPercent,
            helper: 'kg de FAQ pour 100 kg de kiboko, souvent 55 à 60',
            onChanged: (v) async =>
                await notifier.change((s) => s.copyWith(yieldPercent: (v,))),
          ),
          const SizedBox(height: 12),
          NumberField(
            label: 'Décorticage, UGX par kg de FAQ',
            value: input.hullingUgxPerKg,
            helper: '0 si tu ne connais pas le tarif du moulin',
            isRequired: false,
            onChanged: (v) async =>
                await notifier.change((s) => s.copyWith(hullingUgxPerKg: (v,))),
          ),
        ],
      ),
    );
  }
}

class _ConversionCard extends StatelessWidget {
  const new({required this.result});

  final ConverterResult? result;

  @override
  Widget build(BuildContext context) {
    final result = this.result;
    if (result == null) {
      return const ResultsCard(
        children: [
          Text(
            'Il manque un nombre : vérifie le prix, le taux de change et le '
            'rendement.',
          ),
        ],
      );
    }
    return ResultsCard(
      takeaway:
          'Au bord champ, l’écart au future est surtout le coût du chemin '
          'jusqu’au port : usinage, transport, financement, marge. Ce n’est '
          'pas un différentiel FOB.',
      children: [
        _ConversionTable(result: result),
        const Divider(height: 24),
        if (result.basisUsdPerTonne case final basis?)
          ResultRow(
            label: 'FAQ moins future de Londres',
            value: usdPerTonne(basis.round()),
            emphasized: true,
          )
        else
          const Text('Entre le cours de Londres pour voir l’écart.'),
      ],
    );
  }
}

class _ConversionTable extends StatelessWidget {
  const new({required this.result});

  final ConverterResult result;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget cell(String content, TextStyle? style, {bool isLabel = false}) =>
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
          child: Text(
            content,
            style: style,
            textAlign: isLabel ? TextAlign.start : TextAlign.end,
          ),
        );
    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        TableRow(
          children: [
            const SizedBox.shrink(),
            for (final stage in CoffeeStage.values)
              cell(stage.label, text.labelLarge),
          ],
        ),
        for (final unit in PriceUnit.values)
          TableRow(
            children: [
              cell(unit.label, text.bodyLarge, isLabel: true),
              for (final stage in CoffeeStage.values)
                cell(
                  formatNumber(
                    result.priceOf(stage, unit),
                    decimals: unit.decimals,
                  ),
                  text.titleMedium,
                ),
            ],
          ),
      ],
    );
  }
}
