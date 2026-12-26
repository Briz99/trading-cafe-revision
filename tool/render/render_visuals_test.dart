// Renders every course visual to build/visuals/*.png with real fonts, to
// check them by eye: very_good test tool/render/render_visuals_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/course/visuals/course_visual.dart';

Future<void> loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('$root/bin/cache/artifacts/material_fonts/$file')
        .readAsBytesSync();
    loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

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
  setUpAll(() async {
    await loadFont('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]);
    await loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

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
            theme: ThemeData(
              colorSchemeSeed: const Color(0xFF6F4E37),
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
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
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 2);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('build/visuals/$output${dark ? '-dark' : ''}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(data!.buffer.asUint8List());
        });
      });
    }
  }
}
