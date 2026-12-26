import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/market/market_board.dart';
import 'package:trading_cafe_revision/core/market/market_day.dart';
import 'package:trading_cafe_revision/features/converter/converter_notifier.dart';
import 'package:trading_cafe_revision/features/dashboard/alert_tiles.dart';
import 'package:trading_cafe_revision/features/dashboard/dashboard_notifier.dart';
import 'package:trading_cafe_revision/features/dashboard/series_card.dart';
import 'package:trading_cafe_revision/features/dashboard/token_setup.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';

/// Market series and alert thresholds from fpa-toolkit, readable offline.
class DashboardScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(_refreshIfSetUp());
  }

  Future<void> _refreshIfSetUp() async {
    final initial = await ref.read(dashboardProvider.future);
    if (!mounted || !initial.hasToken) return;
    await ref.read(dashboardProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);
    final hasToken = state.value?.hasToken ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord café'),
        actions: [
          if (hasToken)
            IconButton(
              tooltip: 'Changer le jeton GitHub',
              icon: const Icon(Icons.key_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const TokenSetupScreen(),
                ),
              ),
            ),
        ],
      ),
      body: switch (state) {
        AsyncData(:final value) when value.hasToken => _DashboardView(
          state: value,
        ),
        AsyncData() => const TokenSetupView(),
        AsyncError() => RetryView(
          onRetry: () => ref.invalidate(dashboardProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _DashboardView extends ConsumerWidget {
  const new({required this.state});

  final DashboardState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = state.board;
    final text = Theme.of(context).textTheme;
    final today = ref.watch(clockProvider).now();
    return RefreshIndicator(
      onRefresh: ref.read(dashboardProvider.notifier).refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          if (state.isRefreshing) const LinearProgressIndicator(),
          if (state.problem case final problem?) _ProblemCard(problem: problem),
          if (board == null && state.problem == null)
            const Padding(
              padding: EdgeInsetsDirectional.only(top: 24),
              child: Text('Premier chargement des données…'),
            ),
          if (board != null) ...[
            Text(
              'Fichier préparé le ${formatMarketDay(board.builtOn)}. La date de '
              'chaque chiffre est sur sa carte. Tire vers le bas pour '
              'actualiser.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 16),
            AlertSection(board: board),
            const SizedBox(height: 16),
            Text('Marché', style: text.titleMedium),
            const SizedBox(height: 8),
            for (final series in board.series)
              SeriesCard(
                series: series,
                today: today,
                action: series.id == usdUgxSeriesId
                    ? _UseInConverterButton(point: series.last)
                    : null,
              ),
          ],
        ],
      ),
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const new({required this.problem});

  final DashboardProblem problem;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      margin: const EdgeInsetsDirectional.only(bottom: 16),
      child: ListTile(
        leading: Icon(Icons.info_outline, color: colors.onErrorContainer),
        title: Text(
          problem.message,
          style: TextStyle(color: colors.onErrorContainer),
        ),
      ),
    );
  }
}

class _UseInConverterButton extends ConsumerWidget {
  const new({required this.point});

  final MarketPoint point;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton.icon(
    icon: const Icon(Icons.currency_exchange),
    label: const Text('Utiliser dans le convertisseur'),
    onPressed: () async {
      final messenger = ScaffoldMessenger.of(context);
      await ref
          .read(converterProvider.notifier)
          .setExchangeRate(point.value, day: point.day);
      messenger.showSnackBar(
        const SnackBar(content: Text('Taux enregistré dans le convertisseur.')),
      );
    },
  );
}
