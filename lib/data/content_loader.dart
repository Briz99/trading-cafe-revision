import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:trading_cafe_revision/core/content/study_card.dart';

/// Folder holding one JSON file per lesson.
const contentFolder = 'assets/content/';

/// Loads every lesson file bundled with the app, in file-name order.
Future<List<StudyCard>> loadStudyCards(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final paths =
      manifest
          .listAssets()
          .where(
            (path) => path.startsWith(contentFolder) && path.endsWith('.json'),
          )
          .toList()
        ..sort();
  return [
    for (final path in paths)
      ...parseLessonFile(
        jsonDecode(await bundle.loadString(path)) as Map<String, Object?>,
      ),
  ];
}
