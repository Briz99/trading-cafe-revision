import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/converter/converter_screen.dart';
import 'package:trading_cafe_revision/features/dashboard/dashboard_screen.dart';
import 'package:trading_cafe_revision/features/simulators/bridge_simulator_screen.dart';
import 'package:trading_cafe_revision/features/simulators/hedge_simulator_screen.dart';
import 'package:trading_cafe_revision/features/simulators/margin_simulator_screen.dart';
import 'package:trading_cafe_revision/features/simulators/roll_simulator_screen.dart';

class SimulatorsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsetsDirectional.all(24),
    children: [
      Text('Outils', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 16),
      const _SimulatorCard(
        title: 'Convertisseur café',
        subtitle: 'UGX/kg, USD/t, cts/lb · kiboko et FAQ',
        icon: Icons.currency_exchange,
        screen: ConverterScreen(),
      ),
      const _SimulatorCard(
        title: 'Tableau de bord café',
        subtitle: 'Shilling, robusta, prix bord champ, fonds et alertes',
        icon: Icons.monitor_heart_outlined,
        screen: DashboardScreen(),
      ),
      const SizedBox(height: 24),
      Text('Simulateurs', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      const Text('Bouge les curseurs et regarde ce qui change vraiment.'),
      const SizedBox(height: 16),
      const _SimulatorCard(
        title: 'Couverture d’un stock',
        subtitle: 'Leçons 1 et 2 · prix flat, base et résultat couvert',
        icon: Icons.shield_outlined,
        screen: HedgeSimulatorScreen(),
      ),
      const _SimulatorCard(
        title: 'Rouler une couverture',
        subtitle: 'Leçon 3 · contango, backwardation et coût du roll',
        icon: Icons.swap_horiz,
        screen: RollSimulatorScreen(),
      ),
      const _SimulatorCard(
        title: 'Appels de marge',
        subtitle: 'Leçon 4 · P&L couvert contre trésorerie',
        icon: Icons.account_balance_wallet_outlined,
        screen: MarginSimulatorScreen(),
      ),
      const _SimulatorCard(
        title: 'Pont budget-réel',
        subtitle: 'Leçon 6 · volume, base, rolls, MTM, change, financement',
        icon: Icons.waterfall_chart,
        screen: BridgeSimulatorScreen(),
      ),
    ],
  );
}

class _SimulatorCard extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.screen,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget screen;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => screen)),
    ),
  );
}
