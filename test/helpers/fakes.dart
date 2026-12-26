import 'package:flutter_riverpod/misc.dart';
import 'package:trading_cafe_revision/app/providers.dart';
import 'package:trading_cafe_revision/core/clock.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/core/exercises/generators/futures_result_generator.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';
import 'package:trading_cafe_revision/data/document_store.dart';
import 'package:trading_cafe_revision/data/market_board_source.dart';
import 'package:trading_cafe_revision/data/progress_store.dart';
import 'package:trading_cafe_revision/data/reminder_service.dart';
import 'package:trading_cafe_revision/data/settings_store.dart';
import 'package:trading_cafe_revision/data/token_store.dart';

class FixedClock implements Clock {
  new(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

const sampleFlashcard = Flashcard(
  id: 'f1',
  lesson: 1,
  front: 'Taille d’un lot de robusta ?',
  back: '10 tonnes.',
);

const sampleQuiz = QuizCard(
  id: 'q1',
  lesson: 1,
  question: 'Un short gagne quand le prix…',
  options: ['baisse', 'monte'],
  correctIndex: 0,
  explanation: 'Un short gagne quand le prix baisse.',
);

const sampleItems = <StudyItem>[
  CardItem(sampleFlashcard),
  CardItem(sampleQuiz),
  ExerciseItem(FuturesResultGenerator()),
];

/// Records what the app asked of the reminder, without any notification.
class FakeReminderService implements ReminderService {
  new({this.grantPermission = true});

  bool grantPermission;
  int permissionRequests = 0;
  ({int hour, int minute})? scheduled;
  int cancels = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grantPermission;
  }

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async =>
      scheduled = (hour: hour, minute: minute);

  @override
  Future<void> cancel() async {
    scheduled = null;
    cancels++;
  }
}

/// Answers every download with [result] and records the token used.
class FakeMarketBoardSource implements MarketBoardSource {
  new([this.result = const DownloadFailed(DownloadFailure.offline)]);

  DownloadResult result;
  final tokens = <String?>[];

  @override
  Future<DownloadResult> download({required String? token}) async {
    tokens.add(token);
    return result;
  }
}

/// Everything the app needs, faked: in-memory stores, a fixed clock, the
/// sample items and a silent reminder.
List<Override> testOverrides({
  DateTime? now,
  InMemoryProgressStore? progressStore,
  InMemorySettingsStore? settingsStore,
  FakeReminderService? reminder,
  List<StudyItem> items = sampleItems,
  List<CourseLesson> course = const [],
  InMemoryDocumentStore? converterStore,
  InMemoryDocumentStore? boardStore,
  InMemoryTokenStore? tokenStore,
  FakeMarketBoardSource? boardSource,
}) => [
  progressStoreProvider.overrideWithValue(
    progressStore ?? InMemoryProgressStore(),
  ),
  settingsStoreProvider.overrideWithValue(
    settingsStore ?? InMemorySettingsStore(),
  ),
  converterStoreProvider.overrideWithValue(
    converterStore ?? InMemoryDocumentStore(),
  ),
  boardStoreProvider.overrideWithValue(boardStore ?? InMemoryDocumentStore()),
  tokenStoreProvider.overrideWithValue(tokenStore ?? InMemoryTokenStore()),
  marketBoardSourceProvider.overrideWithValue(
    boardSource ?? FakeMarketBoardSource(),
  ),
  reminderServiceProvider.overrideWithValue(reminder ?? FakeReminderService()),
  clockProvider.overrideWithValue(FixedClock(now ?? DateTime(2027, 1, 1, 9))),
  studyItemsProvider.overrideWith((ref) async => items),
  courseProvider.overrideWith((ref) async => course),
];
