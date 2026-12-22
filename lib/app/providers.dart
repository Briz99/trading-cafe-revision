import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trading_cafe_revision/core/clock.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_catalog.dart';
import 'package:trading_cafe_revision/core/exercises/mistake_code.dart';
import 'package:trading_cafe_revision/core/progress/progress_snapshot.dart';
import 'package:trading_cafe_revision/core/session/study_item.dart';
import 'package:trading_cafe_revision/core/srs/review_schedule.dart';
import 'package:trading_cafe_revision/data/content_loader.dart';
import 'package:trading_cafe_revision/data/progress_store.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Overridden in `main()` with the on-device store, and in tests.
final progressStoreProvider = Provider<ProgressStore>(
  (ref) => throw UnimplementedError('progressStoreProvider non injecté'),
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
    await ref.read(progressStoreProvider).write(next.toJson());
    if (ref.mounted) state = AsyncData(next);
  }
}
