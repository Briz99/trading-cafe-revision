import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/market/market_board.dart';

/// Triggered thresholds first, the quiet ones folded below.
class AlertSection extends StatelessWidget {
  const new({required this.board, super.key});

  final MarketBoard board;

  @override
  Widget build(BuildContext context) {
    final triggered = board.triggered;
    final quiet = [
      for (final alert in board.alerts)
        if (!alert.isTriggered) alert,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          triggered.isEmpty
              ? 'Aucun seuil déclenché'
              : triggered.length == 1
              ? '1 seuil déclenché'
              : '${triggered.length} seuils déclenchés',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (final alert in triggered) _TriggeredCard(alert: alert),
        if (quiet.isNotEmpty)
          ExpansionTile(
            tilePadding: EdgeInsetsDirectional.zero,
            title: Text('Sous surveillance (${quiet.length})'),
            children: [
              for (final alert in quiet)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsetsDirectional.zero,
                  title: Text(alert.title),
                  subtitle: Text(alert.message),
                ),
            ],
          ),
      ],
    );
  }
}

class _TriggeredCard extends StatelessWidget {
  const new({required this.alert});

  final MarketAlert alert;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (icon, color) = switch (alert.severity) {
      AlertSeverity.alert => (Icons.error_outline, colors.error),
      AlertSeverity.warning => (Icons.warning_amber, colors.tertiary),
      AlertSeverity.info => (Icons.info_outline, colors.outline),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${alert.severity.label} : ${alert.title}',
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(alert.reading),
                  const SizedBox(height: 4),
                  Text(alert.message, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
