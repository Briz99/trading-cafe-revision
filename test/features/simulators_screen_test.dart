import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/number_format.dart';
import 'package:trading_cafe_revision/features/simulators/hedge_simulator_screen.dart';
import 'package:trading_cafe_revision/features/simulators/margin_simulator_screen.dart';
import 'package:trading_cafe_revision/features/simulators/roll_simulator_screen.dart';
import 'package:trading_cafe_revision/features/simulators/simulators_screen.dart';

Widget host(Widget child) => ProviderScope(
  child: MaterialApp(home: Scaffold(body: child)),
);

void main() {
  testWidgets('the list opens each simulator', (tester) async {
    await tester.pumpWidget(host(const SimulatorsScreen()));
    await tester.tap(find.text('Rouler une couverture'));
    await tester.pumpAndSettle();
    expect(find.byType(RollSimulatorScreen), findsWidgets);
  });

  testWidgets('the hedge simulator starts at the lesson 1 example', (
    tester,
  ) async {
    await tester.pumpWidget(host(const HedgeSimulatorScreen()));
    expect(find.text('${formatNumber(2500)} USD/t'), findsWidgets);
    expect(find.text('0 USD'), findsWidgets);
  });

  testWidgets('a new price scenario redraws the margin results', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3000);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(host(const MarginSimulatorScreen()));
    final before = find.textContaining('USD/t').evaluate().last.widget as Text;
    await tester.tap(find.text('Nouveau scénario de prix'));
    await tester.pump();
    final after = find.textContaining('USD/t').evaluate().last.widget as Text;
    expect(after.data, isNot(before.data));
  });
}
