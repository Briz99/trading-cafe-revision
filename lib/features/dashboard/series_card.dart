import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/market/market_board.dart';
import 'package:trading_cafe_revision/core/market/market_day.dart';
import 'package:trading_cafe_revision/features/dashboard/sparkline.dart';

/// One market series: last value, its date, its change and its curve.
class SeriesCard extends StatelessWidget {
  const new({
    required this.series,
    required this.today,
    this.action,
    super.key,
  });

  final MarketSeries series;
  final DateTime today;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final last = series.last;
    final change = series.change;
    final values = [for (final point in series.points) point.value];
    String format(double value) =>
        formatNumber(value, decimals: series.decimals);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(series.title, style: text.titleSmall),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                text: format(last.value),
                style: text.headlineSmall,
                children: [
                  TextSpan(text: ' ${series.unit}', style: text.bodyMedium),
                ],
              ),
            ),
            if (change != null)
              // Neutral colour: whether a rise is good depends on the
              // position held.
              Text(
                '${formatSigned(change, decimals: series.decimals)} sur '
                '${series.changePeriod}',
              ),
            if (series.isStaleOn(today))
              Text(
                'Dernier chiffre : ${formatMarketDay(last.day)}, ancien, '
                'à vérifier',
                style: text.bodySmall?.copyWith(color: colors.error),
              )
            else
              Text(
                'Dernier chiffre : ${formatMarketDay(last.day)}',
                style: text.bodySmall,
              ),
            if (values.length > 1) ...[
              const SizedBox(height: 12),
              Sparkline(values: values),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatMarketDay(series.points.first.day),
                    style: text.bodySmall,
                  ),
                  Text(formatMarketDay(last.day), style: text.bodySmall),
                ],
              ),
            ],
            if (series.note.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(series.note, style: text.bodySmall),
            ],
            if (action case final action?)
              Align(alignment: AlignmentDirectional.centerStart, child: action),
          ],
        ),
      ),
    );
  }
}
