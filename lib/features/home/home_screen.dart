import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/home/home_summary.dart';
import 'package:trading_cafe_revision/features/practice/practice_setup_screen.dart';
import 'package:trading_cafe_revision/features/session/session_screen.dart';
import 'package:trading_cafe_revision/features/settings/settings_screen.dart';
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

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.all(24),
      children: [
        Row(
          children: [
            Expanded(child: Text('Trading café', style: text.headlineMedium)),
            IconButton(
              onPressed: () => _open(context, const SettingsScreen()),
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Réglages',
            ),
          ],
        ),
        if (summary.countdownDays case final days?) _CountdownCard(days: days),
        const SizedBox(height: 16),
        _DailyGoal(done: summary.answersToday, goal: summary.dailyGoal),
        const SizedBox(height: 8),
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
        const SizedBox(height: 24),
        if (summary.nextSessionSize == 0)
          Text(
            'Rien à réviser pour l’instant. Reviens plus tard, ou entraîne-toi '
            'librement.',
            style: text.bodyLarge,
          )
        else
          FilledButton.icon(
            onPressed: () => _open(context, const SessionScreen()),
            icon: const Icon(Icons.play_arrow),
            label: Text('Commencer la séance (${summary.nextSessionSize})'),
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _open(context, const PracticeSetupScreen()),
          icon: const Icon(Icons.fitness_center),
          label: const Text('Entraînement libre'),
        ),
      ],
    );
  }
}

class _CountdownCard extends StatelessWidget {
  const new({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final message = days == 0
        ? 'C’est le jour J : bienvenue à Kampala.'
        : 'J-$days avant Kampala';
    return Card(
      margin: const EdgeInsetsDirectional.only(top: 12),
      child: ListTile(
        leading: const Icon(Icons.flight_takeoff),
        title: Text(message),
      ),
    );
  }
}

class _DailyGoal extends StatelessWidget {
  const new({required this.done, required this.goal});

  final int done;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final reached = done >= goal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reached
              ? 'Objectif du jour atteint : $done réponses'
              : 'Objectif du jour : $done / $goal réponses',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: goal == 0 ? 1 : (done / goal).clamp(0, 1),
          semanticsLabel: 'Objectif du jour',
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
