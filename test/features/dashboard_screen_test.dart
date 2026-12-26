import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/market/coffee_converter.dart';
import 'package:trading_cafe_revision/data/document_store.dart';
import 'package:trading_cafe_revision/data/market_board_source.dart';
import 'package:trading_cafe_revision/data/token_store.dart';
import 'package:trading_cafe_revision/features/dashboard/dashboard_screen.dart';

import '../helpers/fakes.dart';
import '../helpers/sample_board.dart';

void main() {
  late InMemoryDocumentStore board;
  late InMemoryDocumentStore converter;
  late InMemoryTokenStore token;
  late FakeMarketBoardSource source;

  setUp(() {
    board = InMemoryDocumentStore();
    converter = InMemoryDocumentStore();
    token = InMemoryTokenStore('jeton');
    source = FakeMarketBoardSource(const Downloaded(sampleBoard));
  });

  Future<void> pumpDashboard(WidgetTester tester, {DateTime? now}) async {
    tester.view.physicalSize = const Size(1080, 4200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(
          now: now ?? DateTime(2026, 12, 22),
          boardStore: board,
          converterStore: converter,
          tokenStore: token,
          boardSource: source,
        ),
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('without a token it explains the setup, then loads', (
    tester,
  ) async {
    await token.clear();
    await pumpDashboard(tester);
    expect(source.tokens, isEmpty);
    await tester.enterText(find.byType(TextField), ' nouveau ');
    await tester.pump();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
    expect(source.tokens, ['nouveau']);
    expect(find.text('1 seuil déclenché'), findsOneWidget);
    expect(board.document, sampleBoard);
  });

  testWidgets('offline keeps the last data on screen', (tester) async {
    board.document = sampleBoard;
    source.result = const DownloadFailed(DownloadFailure.offline);
    await pumpDashboard(tester);
    expect(find.textContaining('Pas de connexion'), findsOneWidget);
    expect(find.text('Dollar en shillings'), findsOneWidget);
    expect(board.document, sampleBoard);
  });

  testWidgets('a rejected token says so', (tester) async {
    source.result = const DownloadFailed(DownloadFailure.tokenRejected);
    await pumpDashboard(tester);
    expect(find.textContaining('refuse ce jeton'), findsOneWidget);
  });

  testWidgets('old figures are marked', (tester) async {
    await pumpDashboard(tester, now: DateTime(2027, 2));
    expect(find.textContaining('ancien, à vérifier'), findsNWidgets(3));
  });

  testWidgets('the exchange rate goes to the converter with its own date', (
    tester,
  ) async {
    await pumpDashboard(tester);
    await tester.tap(find.text('Utiliser dans le convertisseur'));
    await tester.pumpAndSettle();
    final saved = ConverterInput.fromJson(converter.document!);
    expect(saved.ugxPerUsd, 4300);
    expect(saved.ugxPerUsdDay, '2026-12-21');
  });
}
