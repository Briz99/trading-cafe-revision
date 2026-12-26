import 'package:meta/meta.dart';
import 'package:trading_cafe_revision/core/course/course_exercises.dart';

/// One lesson of the course, read from `assets/course/lecon_N.md`.
@immutable
class CourseLesson {
  const new({
    required this.number,
    required this.title,
    required this.markdown,
    required this.sections,
    this.exercises = const [],
  });

  /// Builds a lesson from its file. The first `# ` line is the title; each
  /// `### ` heading starts a searchable section. Total.
  factory parse(int number, String markdown, {String exercises = ''}) {
    final lines = markdown.split('\n');
    final titleLine = lines.firstWhere(
      (line) => line.startsWith('# '),
      orElse: () => '# Leçon $number',
    );
    final sections = <CourseSection>[];
    var heading = 'Introduction';
    final body = StringBuffer();
    void close() {
      final text = plainText(body.toString());
      if (text.isNotEmpty) {
        sections.add(
          CourseSection(lesson: number, heading: heading, text: text),
        );
      }
      body.clear();
    }

    for (final line in lines) {
      if (line.startsWith('### ') || line.startsWith('## ')) {
        close();
        heading = line.replaceFirst(RegExp('^#+ '), '').trim();
      } else if (!line.startsWith('# ')) {
        body.writeln(line);
      }
    }
    close();
    final parsedExercises = parseExercises(number, exercises);
    for (final exercise in parsedExercises) {
      sections.add(
        CourseSection(
          lesson: number,
          heading: exercise.heading,
          text: plainText('${exercise.statement}\n${exercise.solution}'),
          isExercise: true,
        ),
      );
    }
    return CourseLesson(
      number: number,
      title: titleLine.substring(2).trim(),
      markdown: markdown,
      sections: sections,
      exercises: parsedExercises,
    );
  }

  final int number;
  final String title;
  final String markdown;
  final List<CourseSection> sections;
  final List<CourseExercise> exercises;

  /// The title without its "Leçon N : " prefix.
  String get topic => title.replaceFirst(RegExp(r'^Leçon \d+ : '), '');
}

@immutable
class CourseSection {
  const new({
    required this.lesson,
    required this.heading,
    required this.text,
    this.isExercise = false,
  });

  final int lesson;
  final String heading;

  /// Section body without Markdown markers, for search and snippets.
  final String text;

  /// True for an exercise and its correction, false for a lesson passage.
  final bool isExercise;
}

@immutable
class SearchHit {
  const new({required this.section, required this.snippet});

  final CourseSection section;
  final String snippet;
}

/// Lowercase, without accents, apostrophes unified: "Échéance" and
/// "echeance" match.
String normalise(String text) {
  final buffer = StringBuffer();
  for (final rune in text.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString().replaceAll('’', "'");
}

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', //
  'ê': 'e', 'ë': 'e', 'î': 'i', 'ï': 'i', 'í': 'i', 'ô': 'o', 'ö': 'o', //
  'ó': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u', 'ÿ': 'y', 'œ': 'oe',
};

/// Markdown markers removed: bold, italics, code, table pipes, list marks.
String plainText(String markdown) => markdown
    .replaceAll(RegExp(r'\[\[visuel:[a-z-]+\]\]'), '')
    .replaceAll(RegExp(r'\*\*|__|`'), '')
    .replaceAll(RegExp(r'(?<=\s|^)\*(?=\S)|(?<=\S)\*(?=\s|$)'), '')
    .replaceAll(RegExp(r'^\s*\|?\s*-{3,}.*$', multiLine: true), '')
    .replaceAll('|', ' ')
    .replaceAll(RegExp(r'^\s*(?:[-*]|\d+\.)\s+', multiLine: true), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Sections containing every meaningful word of [query], those with the
/// most query words in their heading first. Words match on their start, so
/// "couvert" finds "couverture". Total.
List<SearchHit> searchCourse(List<CourseLesson> lessons, String query) {
  final words = normalise(query)
      .split(RegExp(r"[\s']+"))
      .where((w) => w.length >= 2 && !_stopWords.contains(w))
      .toList();
  if (words.isEmpty) return const [];
  bool hasWord(String haystack, String word) =>
      RegExp('(^|[^a-z0-9])${RegExp.escape(word)}').hasMatch(haystack);

  final scored = <(int, SearchHit)>[];
  for (final lesson in lessons) {
    for (final section in lesson.sections) {
      final heading = normalise(section.heading);
      final all = '$heading ${normalise(section.text)}';
      if (!words.every((w) => hasWord(all, w))) continue;
      final score = words.where((w) => hasWord(heading, w)).length;
      scored.add((
        score,
        SearchHit(
          section: section,
          snippet: _snippet(section.text, words.first),
        ),
      ));
    }
  }
  // Stable: equal scores keep the course order.
  final ranked = [
    for (final (i, entry) in scored.indexed) (entry.$1, i, entry.$2),
  ]..sort((a, b) => a.$1 != b.$1 ? b.$1.compareTo(a.$1) : a.$2.compareTo(b.$2));
  return [for (final entry in ranked) entry.$3];
}

const _stopWords = {
  'de',
  'du',
  'des',
  'la',
  'le',
  'les',
  'un',
  'une',
  'et',
  'en',
  'au',
  'aux',
  'ou',
  'a',
  'd',
  'l',
  'sur',
  'par',
  'pour',
  'dans',
  'qu',
  'que',
  'est',
};

/// About 140 characters of [text] around the first match of [word].
String _snippet(String text, String word) {
  final position = normalise(text).indexOf(word);
  if (position < 0 || text.length <= 140) {
    return text.length <= 140 ? text : '${text.substring(0, 140)}…';
  }
  final start = (position - 50).clamp(0, text.length);
  final end = (start + 140).clamp(0, text.length);
  return '${start > 0 ? '…' : ''}${text.substring(start, end)}'
      '${end < text.length ? '…' : ''}';
}
