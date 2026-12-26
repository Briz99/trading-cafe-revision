import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/app/build_info.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/settings/app_settings.dart';
import 'package:trading_cafe_revision/features/settings/backup_section.dart';
import 'package:trading_cafe_revision/features/shared/async_views.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Réglages')),
    body: switch (ref.watch(settingsProvider)) {
      AsyncData(:final value) => _SettingsView(settings: value),
      AsyncError() => RetryView(
        onRetry: () => ref.invalidate(settingsProvider),
      ),
      _ => const LoadingView(),
    },
  );
}

class _SettingsView extends ConsumerWidget {
  const new({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(settingsProvider.notifier);
    Future<void> edit(AppSettings Function(AppSettings) change) async =>
        await notifier.change(change);
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.all(24),
      children: [
        Text('Affichage', style: text.titleMedium),
        const SizedBox(height: 12),
        SegmentedButton<ThemeChoice>(
          segments: const [
            ButtonSegment(value: ThemeChoice.system, label: Text('Auto')),
            ButtonSegment(value: ThemeChoice.light, label: Text('Clair')),
            ButtonSegment(value: ThemeChoice.dark, label: Text('Sombre')),
          ],
          selected: {settings.theme},
          onSelectionChanged: (choice) async =>
              await edit((s) => s.copyWith(theme: choice.first)),
        ),
        const SizedBox(height: 16),
        Text('Taille du texte : ${(settings.textScale * 100).round()} %'),
        Slider(
          value: settings.textScale,
          min: AppSettings.minTextScale,
          max: AppSettings.maxTextScale,
          divisions: 5,
          label: '${(settings.textScale * 100).round()} %',
          onChanged: (value) async => await edit(
            (s) => s.copyWith(textScale: (value * 10).round() / 10),
          ),
        ),
        const Divider(height: 32),
        Text('Révision', style: text.titleMedium),
        const SizedBox(height: 12),
        Text('Objectif du jour : ${settings.dailyGoal} réponses'),
        Slider(
          value: settings.dailyGoal.toDouble(),
          min: 5,
          max: 50,
          divisions: 9,
          label: '${settings.dailyGoal}',
          onChanged: (value) async =>
              await edit((s) => s.copyWith(dailyGoal: value.round())),
        ),
        _ReminderTile(settings: settings, edit: edit),
        _CountdownTile(settings: settings, edit: edit),
        const Divider(height: 32),
        const BackupSection(),
        const Divider(height: 32),
        Text('Version : $appBuildLabel', style: text.bodySmall),
      ],
    );
  }
}

typedef _Edit = Future<void> Function(AppSettings Function(AppSettings));

class _ReminderTile extends StatelessWidget {
  const new({required this.settings, required this.edit});

  final AppSettings settings;
  final _Edit edit;

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    );
    if (picked == null) return;
    await edit(
      (s) =>
          s.copyWith(reminderHour: picked.hour, reminderMinute: picked.minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay(
      hour: settings.reminderHour,
      minute: settings.reminderMinute,
    ).format(context);
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: const Text('Rappel quotidien'),
          subtitle: const Text('Une notification pour ta séance du jour'),
          value: settings.reminderEnabled,
          onChanged: (on) async =>
              await edit((s) => s.copyWith(reminderEnabled: on)),
        ),
        if (settings.reminderEnabled)
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            leading: const Icon(Icons.schedule),
            title: Text('Chaque jour à $time'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () async => await _pickTime(context),
          ),
      ],
    );
  }
}

class _CountdownTile extends StatelessWidget {
  const new({required this.settings, required this.edit});

  final AppSettings settings;
  final _Edit edit;

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: settings.countdownDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked == null) return;
    await edit((s) => s.copyWith(countdownDate: picked));
  }

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(settings.countdownDate);
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: const Text('Compte à rebours avant Kampala'),
          value: settings.countdownEnabled,
          onChanged: (on) async =>
              await edit((s) => s.copyWith(countdownEnabled: on)),
        ),
        if (settings.countdownEnabled)
          ListTile(
            contentPadding: EdgeInsetsDirectional.zero,
            leading: const Icon(Icons.event),
            title: Text('Arrivée le $date'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () async => await _pickDate(context),
          ),
      ],
    );
  }
}
