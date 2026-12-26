import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/app/app.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/data/document_store.dart';
import 'package:trading_cafe_revision/data/progress_store.dart';
import 'package:trading_cafe_revision/data/reminder_service.dart';
import 'package:trading_cafe_revision/data/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final reminders = await LocalNotificationReminderService.create();
  runApp(
    ProviderScope(
      overrides: [
        progressStoreProvider.overrideWithValue(
          SharedPreferencesProgressStore(),
        ),
        settingsStoreProvider.overrideWithValue(
          SharedPreferencesSettingsStore(),
        ),
        converterStoreProvider.overrideWithValue(
          SharedPreferencesDocumentStore('converter_v1'),
        ),
        reminderServiceProvider.overrideWithValue(reminders),
      ],
      child: const RevisionApp(),
    ),
  );
}
