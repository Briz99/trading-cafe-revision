import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/app/app.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/data/progress_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      overrides: [
        progressStoreProvider.overrideWithValue(
          SharedPreferencesProgressStore(),
        ),
      ],
      child: const RevisionApp(),
    ),
  );
}
