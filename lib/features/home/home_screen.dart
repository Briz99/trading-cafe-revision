import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/home/home_summary.dart';
import 'package:trading_cafe_revision/features/session/session_screen.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';

class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(homeSummaryProvider)) {
        AsyncData(:final value) => _HomeView(summary: value),
        AsyncError() => RetryView(
          onRetry: () => ref.invalidate(homeSummaryProvider),
        ),
        _ => const LoadingView(),
      };
}

class _HomeView extends StatelessWidget {
  const new({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.all(24),
      children: [
        Text('Trading café', style: text.headlineMedium),
        const SizedBox(height: 24),
        _CountTile(
          count: summary.dueCount,
          label: 'à réviser maintenant',
          icon: Icons.replay,
        ),
        _CountTile(
          count: summary.newCount,
          label: 'jamais vus',
          icon: Icons.fiber_new_outlined,
        ),
        _CountTile(
          count: summary.seenCount,
          label: 'déjà vus sur ${summary.totalCount}',
          icon: Icons.check_circle_outline,
        ),
        const SizedBox(height: 32),
        if (summary.nextSessionSize == 0)
          Text(
            'Rien à réviser pour l’instant. Reviens plus tard.',
            style: text.bodyLarge,
          )
        else
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SessionScreen()),
            ),
            icon: const Icon(Icons.play_arrow),
            label: Text('Commencer la séance (${summary.nextSessionSize})'),
          ),
      ],
    );
  }
}

class _CountTile extends StatelessWidget {
  const new({required this.count, required this.label, required this.icon});

  final int count;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsetsDirectional.zero,
    leading: Icon(icon),
    title: Text('$count', style: Theme.of(context).textTheme.titleLarge),
    subtitle: Text(label),
  );
}
