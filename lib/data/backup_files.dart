import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';

/// Getting a backup file out of the app and back in.
abstract interface class BackupFiles {
  /// Opens the share sheet (Drive, e-mail, Files…) with the backup.
  Future<void> share({required String document, required String fileName});

  /// Lets the learner pick a backup file; null when cancelled.
  Future<String?> pick();
}

class DeviceBackupFiles implements BackupFiles {
  const new();

  @override
  Future<void> share({
    required String document,
    required String fileName,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            utf8.encode(document),
            mimeType: 'application/json',
            name: fileName,
          ),
        ],
        fileNameOverrides: [fileName],
        subject: 'Sauvegarde Trading café',
      ),
    );
  }

  @override
  Future<String?> pick() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return null;
    return utf8.decode(await files.first.readAsBytes(), allowMalformed: true);
  }
}
