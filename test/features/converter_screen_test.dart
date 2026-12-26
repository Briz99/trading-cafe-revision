import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/core/market/coffee_converter.dart';
import 'package:trading_cafe_revision/data/document_store.dart';
import 'package:trading_cafe_revision/features/converter/converter_screen.dart';

import '../helpers/fakes.dart';

void main() {
  Future<InMemoryDocumentStore> pumpConverter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = InMemoryDocumentStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(converterStore: store),
        child: const MaterialApp(home: ConverterScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return store;
  }

  testWidgets('typing a price converts and saves it', (tester) async {
    final store = await pumpConverter(tester);
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextField).first, '8 640');
    await tester.pumpAndSettle();
    expect(find.text(formatNumber(2000)), findsOneWidget);
    expect(ConverterInput.fromJson(store.document!).amount, 8640);
  });

  testWidgets('a new exchange rate is dated today', (tester) async {
    await pumpConverter(tester);
    expect(find.text('Cours du 18/12/2026'), findsNWidgets(2));
    await tester.enterText(find.byType(TextField).at(1), '4400');
    await tester.pumpAndSettle();
    expect(find.text('Cours du 01/01/2027'), findsOneWidget);
  });

  testWidgets('an emptied field asks for a number', (tester) async {
    await pumpConverter(tester);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();
    expect(find.text('Entre un nombre'), findsOneWidget);
    expect(find.textContaining('Il manque un nombre'), findsOneWidget);
  });
}
