import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/course/markdown_view.dart';
import 'package:trading_cafe_revision/features/course/visuals/course_visual.dart';
import 'package:trading_cafe_revision/features/course/visuals/forward_curve_visual.dart';

Future<void> pumpPhone(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final name in ['gains', 'calendrier', 'escalier-base', 'courbe']) {
    testWidgets('visual "$name" renders on a narrow phone', (tester) async {
      await pumpPhone(tester, CourseVisual(name: name));
      expect(tester.takeException(), isNull);
      expect(find.byType(Card), findsOneWidget);
    });
  }

  testWidgets('an unknown visual shows nothing', (tester) async {
    await pumpPhone(tester, const CourseVisual(name: 'inconnu'));
    expect(find.byType(Card), findsNothing);
  });

  testWidgets('a marker line in a lesson becomes its visual', (tester) async {
    await pumpPhone(
      tester,
      const MarkdownView(markdown: 'Avant.\n\n[[visuel:courbe]]\n\nAprès.'),
    );
    expect(find.byType(ForwardCurveVisual), findsOneWidget);
    expect(find.text('[[visuel:courbe]]'), findsNothing);
  });

  testWidgets('tapping a sale month names the hedge month', (tester) async {
    await pumpPhone(tester, const CourseVisual(name: 'calendrier'));
    await tester.tap(find.text('juin'));
    await tester.pump();
    expect(find.textContaining('la suivante, juillet'), findsOneWidget);
    await tester.tap(find.text('déc.'));
    await tester.pump();
    expect(find.textContaining('janvier de l’année suivante'), findsOneWidget);
  });

  testWidgets('switching the curve shape changes the roll result', (
    tester,
  ) async {
    await pumpPhone(tester, const CourseVisual(name: 'courbe'));
    expect(find.textContaining('stock couvert (short) : −40'), findsOneWidget);
    await tester.tap(find.text('Contango'));
    await tester.pump();
    expect(find.textContaining('stock couvert (short) : +30'), findsOneWidget);
  });
}
