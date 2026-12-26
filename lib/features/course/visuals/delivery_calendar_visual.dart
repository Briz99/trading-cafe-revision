import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/core/exercises/robusta_calendar.dart';

/// The year with the six robusta months marked. Tapping the month of a
/// physical sale highlights the contract to hedge on, with the reason.
class DeliveryCalendarVisual extends StatefulWidget {
  const new({super.key});

  @override
  State<DeliveryCalendarVisual> createState() => _DeliveryCalendarVisualState();
}

class _DeliveryCalendarVisualState extends State<DeliveryCalendarVisual> {
  int _saleMonth = 4;

  @override
  Widget build(BuildContext context) {
    final hedge = hedgeMonthFor(_saleMonth);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Touche le mois de ta vente physique.'),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 6.0;
            final width = (constraints.maxWidth - spacing * 3) / 4;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (var month = 1; month <= 12; month++)
                  SizedBox(
                    width: width,
                    child: _MonthCell(
                      month: month,
                      isContract: robustaContractMonths.contains(month),
                      isSale: month == _saleMonth,
                      isHedge: month == hedge,
                      onTap: () => setState(() => _saleMonth = month),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 10),
        Text(
          _explanation(_saleMonth, hedge),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Encadré : mois de contrat ICE. Plein : ta vente, puis l’échéance '
          'de couverture.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  static String _explanation(int sale, int hedge) {
    final saleName = monthName(sale);
    final hedgeName = monthName(hedge);
    final next = hedge < sale ? '$hedgeName de l’année suivante' : hedgeName;
    if (robustaContractMonths.contains(sale)) {
      return 'Vente en $saleName : le contrat $saleName entre en livraison '
          'dès la fin du mois précédent, trop tôt. On se couvre sur $next.';
    }
    return 'Vente en $saleName : il n’y a pas d’échéance $saleName. On se '
        'couvre sur la suivante, $next.';
  }
}

/// Usual French abbreviations: juin and juillet stay distinct.
const _shortNames = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

class _MonthCell extends StatelessWidget {
  const new({
    required this.month,
    required this.isContract,
    required this.isSale,
    required this.isHedge,
    required this.onTap,
  });

  final int month;
  final bool isContract;
  final bool isSale;
  final bool isHedge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fill = isSale
        ? colors.secondaryContainer
        : isHedge
        ? colors.primary
        : colors.surface;
    final ink = isHedge ? colors.onPrimary : colors.onSurface;
    final name = monthName(month);
    final role = isSale
        ? 'vente'
        : isHedge
        ? 'couverture'
        : isContract
        ? 'ICE'
        : '';
    return Semantics(
      button: true,
      selected: isSale,
      label: '$name${role.isEmpty ? '' : ', $role'}',
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: isContract ? colors.primary : colors.outlineVariant,
            width: isContract ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _shortNames[month - 1],
                  style: TextStyle(color: ink, fontWeight: FontWeight.bold),
                ),
                if (role.isNotEmpty)
                  Text(role, style: TextStyle(color: ink, fontSize: 10)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
