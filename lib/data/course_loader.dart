import 'package:flutter/services.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';

const courseFolder = 'assets/course/';

/// Loads every lesson of the course bundled with the app, in lesson order,
/// each with its exercises.
Future<List<CourseLesson>> loadCourse(AssetBundle bundle) async {
  final manifest = await AssetManifest.loadFromAssetBundle(bundle);
  final lessonFile = RegExp(r'lecon_(\d+)\.md$');
  final files = [
    for (final path in manifest.listAssets())
      if (path.startsWith(courseFolder))
        if (lessonFile.firstMatch(path) case final match?)
          (number: int.parse(match.group(1)!), path: path),
  ]..sort((a, b) => a.number.compareTo(b.number));
  return [
    for (final file in files)
      CourseLesson.parse(
        file.number,
        await bundle.loadString(file.path),
        exercises: await bundle.loadString(
          '${courseFolder}exercices_${file.number}.md',
        ),
      ),
  ];
}
