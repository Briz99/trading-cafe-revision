import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/backup/backup.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/session/practice_planner.dart';
import 'package:trading_cafe_revision/core/settings/app_settings.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';
import 'package:trading_cafe_revision/data/backup_files.dart';
import 'package:trading_cafe_revision/data/progress_store.dart';
import 'package:trading_cafe_revision/data/settings_store.dart';
import 'package:trading_cafe_revision/features/session/session_notifier.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';
import 'package:trading_cafe_revision/features/settings/backup_actions.dart';

import '../helpers/fakes.dart';

class FakeBackupFiles implements BackupFiles {
  String? shared;
  String? toPick;

  @override
  Future<void> share({
    required String document,
    required String fileName,
  }) async => shared = document;

  @override
  Future<String?> pick() async => toPick;
}

void main() {
  late FakeReminderService reminder;
  late InMemorySettingsStore settingsStore;
  late InMemoryProgressStore progressStore;
  late FakeBackupFiles files;
  late ProviderContainer container;

  setUp(() {
    reminder = FakeReminderService();
    settingsStore = InMemorySettingsStore();
    progressStore = InMemoryProgressStore();
    files = FakeBackupFiles();
    container = ProviderContainer.test(
      overrides: [
        ...testOverrides(
          reminder: reminder,
          settingsStore: settingsStore,
          progressStore: progressStore,
        ),
        backupFilesProvider.overrideWithValue(files),
      ],
    );
  });

  Future<void> changeSettings(AppSettings Function(AppSettings) edit) =>
      container.read(settingsProvider.notifier).change(edit);

  group('reminder', () {
    test('turning it on asks permission, saves and schedules', () async {
      await changeSettings((s) => s.copyWith(reminderEnabled: true));
      expect(reminder.permissionRequests, 1);
      expect(reminder.scheduled, (hour: 8, minute: 30));
      expect(
        AppSettings.fromJson(settingsStore.document!).reminderEnabled,
        true,
      );
    });

    test('a new time reschedules without asking again', () async {
      await changeSettings((s) => s.copyWith(reminderEnabled: true));
      await changeSettings((s) => s.copyWith(reminderHour: 19));
      expect(reminder.permissionRequests, 1);
      expect(reminder.scheduled, (hour: 19, minute: 30));
    });

    test('a refused permission leaves the switch off', () async {
      reminder.grantPermission = false;
      await changeSettings((s) => s.copyWith(reminderEnabled: true));
      expect(
        (await container.read(settingsProvider.future)).reminderEnabled,
        false,
      );
      expect(reminder.scheduled, isNull);
    });

    test('turning it off cancels it', () async {
      await changeSettings((s) => s.copyWith(reminderEnabled: true));
      await changeSettings((s) => s.copyWith(reminderEnabled: false));
      expect(reminder.scheduled, isNull);
      expect(reminder.cancels, 1);
    });
  });

  test('free practice counts answers but leaves the schedule', () async {
    const request = PracticeSessionRequest(
      lessons: {1},
      kinds: {ItemKind.quiz},
      size: 1,
    );
    await container.read(sessionProvider(request).future);
    await container.read(sessionProvider(request).notifier).answerQuiz(0);
    final saved = ProgressSnapshot.fromJson(progressStore.document!);
    expect(saved.states, isEmpty);
    expect(saved.stats['card:q1']!.correct, 1);
    expect(saved.answersOn(DateTime(2027)), 1);
  });

  test('a backup exported then restored brings everything back', () async {
    await container
        .read(progressProvider.notifier)
        .record(itemId: 'card:f1', grade: ReviewGrade.good);
    await changeSettings((s) => s.copyWith(dailyGoal: 35));
    final actions = container.read(backupActionsProvider);
    await actions.export();
    expect(files.shared, contains('trading-cafe-revision'));

    await container
        .read(progressProvider.notifier)
        .replace(const ProgressSnapshot());
    await changeSettings((s) => s.copyWith(dailyGoal: 5));

    files.toPick = files.shared;
    final read = (await actions.pick())! as BackupRead;
    await actions.restore(read);
    expect((await container.read(settingsProvider.future)).dailyGoal, 35);
    expect(
      (await container.read(progressProvider.future)).states,
      contains('card:f1'),
    );
  });
}
