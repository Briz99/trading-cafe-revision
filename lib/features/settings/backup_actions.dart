import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/backup/backup.dart';
import 'package:trading_cafe_revision/core/calendar.dart';

final backupActionsProvider = Provider<BackupActions>(BackupActions.new);

/// Export and restore of the learner's data. Restoring is two steps so the
/// screen can ask for confirmation before anything is replaced.
class BackupActions {
  new(this._ref);

  final Ref _ref;

  Future<void> export() async {
    final now = _ref.read(clockProvider).now();
    final document = buildBackup(
      progress: await _ref.read(progressProvider.future),
      settings: await _ref.read(settingsProvider.future),
      now: now,
    );
    await _ref
        .read(backupFilesProvider)
        .share(
          document: document,
          fileName: 'trading-cafe-sauvegarde-${dayKey(now)}.json',
        );
  }

  /// Lets the learner pick a file and checks it. Changes nothing. Null when
  /// the picker was cancelled.
  Future<BackupReadResult?> pick() async {
    final text = await _ref.read(backupFilesProvider).pick();
    return text == null ? null : readBackup(text);
  }

  /// Replaces progress and settings with the backup's.
  Future<void> restore(BackupRead backup) async {
    await _ref.read(progressProvider.notifier).replace(backup.progress);
    await _ref.read(settingsProvider.notifier).change((_) => backup.settings);
  }
}
