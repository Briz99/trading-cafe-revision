import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/exercise_catalog.dart';

void main() => runApp(const RevisionApp());

/// Temporary shell: the home, session and progress screens come next.
class RevisionApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Trading café',
    theme: ThemeData(colorSchemeSeed: const Color(0xFF6F4E37)),
    home: const _CatalogScreen(),
  );
}

class _CatalogScreen extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Trading café')),
    body: ListView(
      children: [
        for (final generator in exerciseCatalog)
          ListTile(
            title: Text(generator.title),
            subtitle: Text('Leçon ${generator.lesson}'),
          ),
      ],
    ),
  );
}
