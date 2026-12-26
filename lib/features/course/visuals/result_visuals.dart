import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/simulators/bridge_simulation.dart';
import 'package:trading_cafe_revision/core/visuals/result_stories.dart';
import 'package:trading_cafe_revision/features/shared/bar_rows.dart';

/// Lesson 4: same hedge, same day, seen in the P&L and in cash.
class ProfitVersusCashVisual extends StatefulWidget {
  const new({super.key});

  @override
  State<ProfitVersusCashVisual> createState() => _ProfitVersusCashState();
}

class _ProfitVersusCashState extends State<ProfitVersusCashVisual> {
  static const _scale = 13000;
  HedgeDay _day = hedgeWeek.last;

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme.labelLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<HedgeDay>(
          showSelectedIcon: false,
          segments: [
            for (final day in hedgeWeek)
              ButtonSegment(value: day, label: Text(day.date)),
          ],
          selected: {_day},
          onSelectionChanged: (s) => setState(() => _day = s.first),
        ),
        const SizedBox(height: 8),
        Text('Le mars cote ${formatNumber(_day.futuresPrice)} USD/t.'),
        const SizedBox(height: 12),
        Text('Dans le P&L (USD)', style: titles),
        const SizedBox(height: 4),
        BarRows.values(
          [
            ('Stock, latent', _day.stock),
            ('Futures vendus', _day.futures),
            ('P&L total', _day.profit),
          ],
          min: -_scale,
          max: _scale,
        ),
        const SizedBox(height: 10),
        Text('En trésorerie (USD)', style: titles),
        const SizedBox(height: 4),
        BarRows.values(
          [('Appels de marge cumulés', _day.cash)],
          min: -_scale,
          max: _scale,
        ),
        const SizedBox(height: 4),
        const Text(
          'Le P&L reste à zéro tous les jours. La trésorerie, elle, suit les '
          'futures seuls : le stock ne paie qu’à la vente.',
        ),
      ],
    );
  }
}

/// Lesson 4: what is settled and what can still turn, around lesson 3's roll.
class RealisedUnrealisedVisual extends StatefulWidget {
  const new({super.key});

  @override
  State<RealisedUnrealisedVisual> createState() => _RealisedState();
}

class _RealisedState extends State<RealisedUnrealisedVisual> {
  static const _scale = 23000;
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    final stage = rollStages[_index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('L’exemple des 100 t de la leçon 3, en USD.'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (i, option) in rollStages.indexed)
              ChoiceChip(
                label: Text(option.label),
                selected: i == _index,
                showCheckmark: false,
                onSelected: (_) => setState(() => _index = i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        BarRows.values(
          [
            ('Réalisé : acquis', stage.realised),
            ('Latent : peut se retourner', stage.unrealised),
            ('Total', stage.total),
          ],
          min: -_scale,
          max: _scale,
        ),
        const SizedBox(height: 4),
        Text(stage.comment),
      ],
    );
  }
}

/// Lesson 5: the P&L with and without hedge accounting, period by period.
class HedgeTimingVisual extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme.labelLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Sans comptabilité de couverture (USD)', style: titles),
        const SizedBox(height: 4),
        BarRows.values([for (final p in hedgeTiming) (p.label, p.without)]),
        const SizedBox(height: 10),
        Text('Avec couverture de juste valeur (USD)', style: titles),
        const SizedBox(height: 4),
        BarRows.values(
          [for (final p in hedgeTiming) (p.label, p.withHedgeAccounting)],
          min: -12900,
          max: 12900,
        ),
        const SizedBox(height: 4),
        const Text(
          'Le cumul est le même : seul le moment change. Prix inchangé en '
          'janvier, marge commerciale non comptée.',
        ),
      ],
    );
  }
}

/// Lesson 6: the month's P&L as a waterfall.
class ProfitWaterfallVisual extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('En USD. Chaque barre part de la fin de la précédente.'),
      const SizedBox(height: 10),
      BarRows.waterfall(profitWaterfall(DeskMonth.lessonActual)),
    ],
  );
}

/// Lesson 6: from budget to actual, one bar per effect.
class BridgeWaterfallVisual extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('En USD. Pour changer le réel : onglet Simuler.'),
      const SizedBox(height: 10),
      BarRows.waterfall(
        bridgeWaterfall(DeskMonth.budget, DeskMonth.lessonActual),
      ),
    ],
  );
}
