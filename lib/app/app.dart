import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/home/home_screen.dart';
import 'package:trading_cafe_revision/features/progress/progress_screen.dart';
import 'package:trading_cafe_revision/features/simulators/simulators_screen.dart';

/// Coffee brown, used as the seed of the colour scheme.
const _seedColor = Color(0xFF6F4E37);

class RevisionApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Trading café',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: _seedColor),
    darkTheme: ThemeData(
      colorSchemeSeed: _seedColor,
      brightness: Brightness.dark,
    ),
    home: const AppShell(),
  );
}

/// Three tabs: today's session, simulators and progress.
class AppShell extends StatefulWidget {
  const new({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: IndexedStack(
        index: _tab,
        children: const [HomeScreen(), SimulatorsScreen(), ProgressScreen()],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (tab) => setState(() => _tab = tab),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.school_outlined),
          selectedIcon: Icon(Icons.school),
          label: 'Réviser',
        ),
        NavigationDestination(
          icon: Icon(Icons.tune_outlined),
          selectedIcon: Icon(Icons.tune),
          label: 'Simuler',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: 'Progression',
        ),
      ],
    ),
  );
}
