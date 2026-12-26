import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_cafe_revision/core/clock.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_catalog.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';
import 'package:trading_cafe_revision/core/settings/app_settings.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';
import 'package:trading_cafe_revision/data/backup_files.dart';
import 'package:trading_cafe_revision/data/content_loader.dart';
import 'package:trading_cafe_revision/data/course_loader.dart';
import 'package:trading_cafe_revision/data/document_store.dart';
import 'package:trading_cafe_revision/data/market_board_source.dart';
import 'package:trading_cafe_revision/data/progress_store.dart';
import 'package:trading_cafe_revision/data/reminder_service.dart';
import 'package:trading_cafe_revision/data/settings_store.dart';
import 'package:trading_cafe_revision/data/token_store.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Overridden in `main()` with the on-device store, and in tests.
final progressStoreProvider = Provider<ProgressStore>(
  (ref) => throw UnimplementedError('progressStoreProvider non injecté'),
);

/// Overridden in `main()` with the on-device store, and in tests.
final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('settingsStoreProvider non injecté'),
);

/// Overridden in `main()` with local notifications, and in tests.
final reminderServiceProvider = Provider<ReminderService>(
  (ref) => throw UnimplementedError('reminderServiceProvider non injecté'),
);

/// The converter's numbers. Overridden in `main()` and in tests.
final converterStoreProvider = Provider<DocumentStore>(
  (ref) => throw UnimplementedError('converterStoreProvider non injecté'),
);

/// The last dashboard file received. Overridden in `main()` and in tests.
final boardStoreProvider = Provider<DocumentStore>(
  (ref) => throw UnimplementedError('boardStoreProvider non injecté'),
);

/// Overridden in `main()` with encrypted storage, and in tests.
final tokenStoreProvider = Provider<TokenStore>(
  (ref) => throw UnimplementedError('tokenStoreProvider non injecté'),
);

/// Overridden in `main()` with GitHub, and in tests.
final marketBoardSourceProvider = Provider<MarketBoardSource>(
  (ref) => throw UnimplementedError('marketBoardSourceProvider non injecté'),
);

final backupFilesProvider = Provider<BackupFiles>(
  (ref) => const DeviceBackupFiles(),
);

final assetBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

/// Every item the learner can review: lesson cards, then exercise kinds.
final studyItemsProvider = FutureProvider<List<StudyItem>>((ref) async {
  final cards = await loadStudyCards(ref.watch(assetBundleProvider));
  return [
    for (final card in cards) CardItem(card),
    for (final generator in exerciseCatalog) ExerciseItem(generator),
  ];
});

/// The course to read, one lesson per bundled Markdown file.
final courseProvider = FutureProvider<List<CourseLesson>>(
  (ref) => loadCourse(ref.watch(assetBundleProvider)),
);

final progressProvider =
    AsyncNotifierProvider<ProgressNotifier, ProgressSnapshot>(
      ProgressNotifier.new,
    );

/// Owns the learner's progress. [record] is the only way to change it.
class ProgressNotifier extends AsyncNotifier<ProgressSnapshot> {
  @override
  Future<ProgressSnapshot> build() async {
    final document = await ref.watch(progressStoreProvider).read();
    return document == null
        ? const ProgressSnapshot()
        : ProgressSnapshot.fromJson(document);
  }

  /// Records one review: persisted first, then published.
  Future<void> record({
    required String itemId,
    required ReviewGrade grade,
    List<MistakeCode> mistakesMade = const [],
  }) async {
    final current = await future;
    final next = current.recordReview(
      itemId: itemId,
      grade: grade,
      now: ref.read(clockProvider).now(),
      mistakesMade: mistakesMade,
    );
    await _save(next);
  }

  /// Records a free-practice answer: statistics and daily goal only.
  Future<void> recordPractice({
    required String itemId,
    required bool wasCorrect,
    List<MistakeCode> mistakesMade = const [],
  }) async {
    final current = await future;
    await _save(
      current.recordPractice(
        itemId: itemId,
        wasCorrect: wasCorrect,
        now: ref.read(clockProvider).now(),
        mistakesMade: mistakesMade,
      ),
    );
  }

  /// Replaces the whole history, for a restored backup.
  Future<void> replace(ProgressSnapshot snapshot) => _save(snapshot);

  Future<void> _save(ProgressSnapshot next) async {
    await ref.read(progressStoreProvider).write(next.toJson());
    if (ref.mounted) state = AsyncData(next);
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Owns the settings. [change] persists first, then keeps the daily
/// reminder in line with them.
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final document = await ref.watch(settingsStoreProvider).read();
    return document == null
        ? const AppSettings()
        : AppSettings.fromJson(document);
  }

  Future<void> change(AppSettings Function(AppSettings current) edit) async {
    final current = await future;
    var next = edit(current);
    final reminder = ref.read(reminderServiceProvider);
    if (next.reminderEnabled) {
      final turnedOn = !current.reminderEnabled;
      if (turnedOn && !await reminder.requestPermission()) {
        // Permission refused: keep the switch off rather than pretend.
        next = next.copyWith(reminderEnabled: false);
      }
    }
    await ref.read(settingsStoreProvider).write(next.toJson());
    if (next.reminderEnabled) {
      await reminder.scheduleDaily(
        hour: next.reminderHour,
        minute: next.reminderMinute,
      );
    } else if (current.reminderEnabled) {
      await reminder.cancel();
    }
    if (ref.mounted) state = AsyncData(next);
  }
}
