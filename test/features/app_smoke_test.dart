import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_cafe_revision/app/app.dart';

import '../helpers/fakes.dart';

void main() {
  testWidgets('a first session can be opened and a flashcard reviewed', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(overrides: testOverrides(), child: const RevisionApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Commencer la séance (3)'), findsOneWidget);
    await tester.tap(find.text('Commencer la séance (3)'));
    await tester.pumpAndSettle();

    expect(find.text(sampleFlashcard.front), findsOneWidget);
    await tester.tap(find.text('Voir la réponse'));
    await tester.pumpAndSettle();
    expect(find.text(sampleFlashcard.back), findsOneWidget);

    await tester.tap(find.text('Bien'));
    await tester.pumpAndSettle();
    expect(find.text(sampleQuiz.question), findsOneWidget);
  });

  testWidgets('the home shows the countdown and the daily goal', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(overrides: testOverrides(), child: const RevisionApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('J-18 avant Kampala'), findsOneWidget);
    expect(find.text('Objectif du jour : 0 / 20 réponses'), findsOneWidget);
  });

  testWidgets('the progress tab lists lesson 1', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: testOverrides(), child: const RevisionApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Progression').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Leçon 1'), findsOneWidget);
  });
}
