// Renders every course visual to build/visuals/*.png with real fonts, to
// check them by eye: very_good test tool/render/render_visuals_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/course/visuals/course_visual.dart';

import 'render_fonts.dart';

/// Visual name, output name, and labels to tap first.
const shots = <(String, String, List<String>)>[
  ('gains', 'gains', []),
  ('calendrier', 'calendrier', []),
  ('escalier-base', 'escalier-base', []),
  ('courbe', 'courbe-backwardation', []),
  ('courbe', 'courbe-contango', ['Contango']),
  ('resultat-tresorerie', 'resultat-tresorerie', []),
  ('realise-latent', 'realise-latent', []),
  ('decalage', 'decalage', []),
  ('oci', 'oci-cloture', []),
  ('oci', 'oci-vente', ['Vente, mars']),
  ('cascade-pl', 'cascade-pl', []),
  ('cascade-pont', 'cascade-pont', []),
];

void main() {
  setUpAll(loadRealFonts);

  for (final dark in [false, true]) {
    for (final (name, output, taps) in shots) {
      testWidgets('$output ${dark ? 'dark' : 'light'}', (tester) async {
        tester.view
          ..physicalSize = const Size(1080, 3000)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: appTheme(dark: dark),
            home: Scaffold(
              body: SingleChildScrollView(
                child: RepaintBoundary(
                  key: key,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CourseVisual(name: name),
                  ),
                ),
              ),
            ),
          ),
        );
        for (final label in taps) {
          await tester.tap(find.text(label));
        }
        await tester.pumpAndSettle();
        await savePicture(tester, key, '$output${dark ? '-dark' : ''}');
      });
    }
  }
}
