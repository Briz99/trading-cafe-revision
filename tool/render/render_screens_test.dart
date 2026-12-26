// Draws whole screens to build/visuals/ecran-*.png with real fonts, to
// check them by eye. CI keeps them as the "captures" artifact.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/course/course_index.dart';
import 'package:trading_cafe_revision/data/market_board_source.dart';
import 'package:trading_cafe_revision/data/token_store.dart';
import 'package:trading_cafe_revision/features/converter/converter_screen.dart';
import 'package:trading_cafe_revision/features/course/course_screen.dart';
import 'package:trading_cafe_revision/features/course/exercises_screen.dart';
import 'package:trading_cafe_revision/features/dashboard/dashboard_screen.dart';
import 'package:trading_cafe_revision/features/simulators/simulators_screen.dart';

import '../../test/helpers/fakes.dart';
import '../../test/helpers/sample_board.dart';
import 'render_fonts.dart';

final List<CourseLesson> _lessons = [
  for (var n = 1; n <= 6; n++)
    CourseLesson.parse(
      n,
      File('assets/course/lecon_$n.md').readAsStringSync(),
      exercises: File('assets/course/exercices_$n.md').readAsStringSync(),
    ),
];

/// Output name, screen, and labels to tap first.
final _shots = <(String, Widget, List<String>)>[
  ('cours', const Scaffold(body: CourseScreen()), []),
  ('cours-exercices', const Scaffold(body: CourseScreen()), ['Exercices']),
  (
    'exercices-4',
    ExercisesScreen(lesson: _lessons[3]),
    ['Voir la correction', 'Voir la correction'],
  ),
  ('outils', const Scaffold(body: SimulatorsScreen()), []),
  ('convertisseur', const ConverterScreen(), []),
  ('tableau-de-bord', const DashboardScreen(), []),
];

void main() {
  setUpAll(loadRealFonts);

  for (final dark in [false, true]) {
    for (final (name, screen, taps) in _shots) {
      testWidgets('$name ${dark ? 'dark' : 'light'}', (tester) async {
        tester.view
          ..physicalSize = const Size(1080, 3600)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: testOverrides(
              course: _lessons,
              now: DateTime(2026, 12, 26),
              tokenStore: InMemoryTokenStore('jeton'),
              boardSource: FakeMarketBoardSource(const Downloaded(sampleBoard)),
            ),
            child: RepaintBoundary(
              key: key,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: appTheme(dark: dark),
                home: screen,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final label in taps) {
          await tester.tap(find.text(label).first);
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
        await savePicture(tester, key, 'ecran-$name${dark ? '-dark' : ''}');
      });
    }
  }
}
