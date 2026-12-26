import 'package:material_ui/material_ui.dart';

/// Lesson 5: where the result of a cash flow hedge goes, at the closing and
/// then when the hedged sale happens. Figures of the EUR 1m example.
class OciFlowVisual extends StatefulWidget {
  const new({super.key});

  @override
  State<OciFlowVisual> createState() => _OciFlowVisualState();
}

class _OciFlowVisualState extends State<OciFlowVisual> {
  bool _atSale = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: false, label: Text('Clôture, janvier')),
          ButtonSegment(value: true, label: Text('Vente, mars')),
        ],
        selected: {_atSale},
        onSelectionChanged: (s) => setState(() => _atSale = s.first),
      ),
      const SizedBox(height: 14),
      if (_atSale) const _SaleFlow() else const _ClosingFlow(),
    ],
  );
}

class _ClosingFlow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _FlowBox(title: 'Contrat de change', amount: '+20 000 USD'),
      SizedBox(height: 4),
      _Split(
        left: _Branch(
          label: 'partie efficace',
          box: _FlowBox(
            title: 'Capitaux propres (OCI)',
            amount: '+19 200',
            kind: _BoxKind.waiting,
          ),
        ),
        right: _Branch(
          label: 'le reste',
          box: _FlowBox(
            title: 'Résultat (P&L)',
            amount: '+800',
            kind: _BoxKind.profit,
          ),
        ),
      ),
      SizedBox(height: 10),
      Text(
        'La vente n’a pas encore eu lieu : le gain efficace attend en '
        'capitaux propres, hors du P&L.',
      ),
    ],
  );
}

class _SaleFlow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Split(
        left: _FlowBox(
          title: 'Capitaux propres (OCI)',
          amount: 'environ +30 000',
          kind: _BoxKind.waiting,
        ),
        right: _FlowBox(title: 'Vente à 1,0400', amount: '1 040 000 USD'),
      ),
      _Split(
        left: _Arrow(label: 'recyclage'),
        right: _Arrow(label: 'vente'),
      ),
      _FlowBox(
        title: 'Chiffre d’affaires (P&L)',
        amount: 'environ 1 070 000 USD',
        kind: _BoxKind.profit,
      ),
      SizedBox(height: 10),
      Text(
        'La réserve quitte les capitaux propres et rejoint la vente dans le '
        'même mois : le cours de 1,0700 est garanti.',
      ),
    ],
  );
}

class _Split extends StatelessWidget {
  const new({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    ),
  );
}

class _Branch extends StatelessWidget {
  const new({required this.label, required this.box});

  final String label;
  final Widget box;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Arrow(label: label),
      Expanded(child: box),
    ],
  );
}

class _Arrow extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.symmetric(vertical: 4),
    child: Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const ExcludeSemantics(child: Icon(Icons.arrow_downward, size: 22)),
      ],
    ),
  );
}

enum _BoxKind { source, waiting, profit }

class _FlowBox extends StatelessWidget {
  const new({
    required this.title,
    required this.amount,
    this.kind = _BoxKind.source,
  });

  final String title;
  final String amount;
  final _BoxKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (fill, ink) = switch (kind) {
      _BoxKind.source => (colors.surface, colors.onSurface),
      _BoxKind.waiting => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      _BoxKind.profit => (colors.primaryContainer, colors.onPrimaryContainer),
    };
    return Container(
      padding: const EdgeInsetsDirectional.all(10),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: ink),
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}
