import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/practice/practice_setup_screen.dart';
import 'package:trading_cafe_revision/features/settings/settings_screen.dart';

import '../helpers/fakes.dart';

void main() {
  for (final (name, screen) in [
    ('settings', const SettingsScreen()),
    ('practice setup', const PracticeSetupScreen()),
  ]) {
    testWidgets('$name renders on a narrow phone without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides(),
          child: MaterialApp(home: screen),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('practice cannot start without any type selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(),
        child: const MaterialApp(home: PracticeSetupScreen()),
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Fiches', 'Quiz', 'Calculs']) {
      await tester.tap(find.text(label));
    }
    await tester.pump();
    final button = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Commencer'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(button.onPressed, isNull);
  });
}
