import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/backup/backup.dart';
import 'package:trading_cafe_revision/features/settings/backup_actions.dart';

class BackupSection extends ConsumerWidget {
  const new({super.key});

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(backupActionsProvider);
    final messenger = ScaffoldMessenger.of(context);
    final result = await actions.pick();
    if (result == null || !context.mounted) return;
    switch (result) {
      case BackupRejected(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
      case final BackupRead backup:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => const _ConfirmRestoreDialog(),
        );
        if (confirmed != true) return;
        await actions.restore(backup);
        messenger.showSnackBar(
          const SnackBar(content: Text('Sauvegarde restaurée.')),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.read(backupActionsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Sauvegarde', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        const Text(
          'Exporte ta progression et tes réglages dans un fichier (Drive, '
          'e-mail…) pour les retrouver après une réinstallation.',
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: actions.export,
          icon: const Icon(Icons.upload_file),
          label: const Text('Exporter'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async => await _restore(context, ref),
          icon: const Icon(Icons.download),
          label: const Text('Restaurer une sauvegarde'),
        ),
      ],
    );
  }
}

class _ConfirmRestoreDialog extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Restaurer cette sauvegarde ?'),
    content: const Text(
      'Ta progression et tes réglages actuels seront remplacés par ceux du '
      'fichier.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: const Text('Annuler'),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(true),
        child: const Text('Restaurer'),
      ),
    ],
  );
}
