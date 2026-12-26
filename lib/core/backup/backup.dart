import 'dart:convert';

import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/settings/app_settings.dart';

/// Identifies a backup file made by this app.
const backupFormat = 'trading-cafe-revision';

/// Highest backup version this app can read.
const backupVersion = 1;

/// A full backup: progress and settings, in a versioned envelope.
String buildBackup({
  required ProgressSnapshot progress,
  required AppSettings settings,
  required DateTime now,
}) => const JsonEncoder.withIndent('  ').convert({
  'format': backupFormat,
  'version': backupVersion,
  'exportedAt': now.toUtc().toIso8601String(),
  'progress': jsonDecode(progress.toJson()),
  'settings': settings.toMap(),
});

@immutable
sealed class BackupReadResult {
  const new();
}

final class BackupRead extends BackupReadResult {
  const new({required this.progress, required this.settings});

  final ProgressSnapshot progress;
  final AppSettings settings;
}

/// Why a file cannot be restored. [message] is shown to the learner.
final class BackupRejected extends BackupReadResult {
  const new(this.message);

  final String message;
}

/// Reads a backup without changing anything. Total: never throws.
BackupReadResult readBackup(String text) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return const BackupRejected('Ce fichier n’est pas une sauvegarde lisible.');
  }
  if (decoded is! Map<String, Object?> || decoded['format'] != backupFormat) {
    return const BackupRejected(
      'Ce fichier n’est pas une sauvegarde de Trading café.',
    );
  }
  final version = decoded['version'];
  if (version is! int || version > backupVersion) {
    return const BackupRejected(
      'Cette sauvegarde vient d’une version plus récente de l’appli : '
      'mets d’abord l’appli à jour.',
    );
  }
  final progress = decoded['progress'];
  final settings = decoded['settings'];
  if (progress is! Map<String, Object?> || settings is! Map<String, Object?>) {
    return const BackupRejected('Cette sauvegarde est incomplète.');
  }
  return BackupRead(
    progress: ProgressSnapshot.fromJson(jsonEncode(progress)),
    settings: AppSettings.fromMap(settings),
  );
}
