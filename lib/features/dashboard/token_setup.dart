import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/dashboard/dashboard_notifier.dart';

/// Replaces the token, from the dashboard's key icon.
class TokenSetupScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Jeton GitHub')),
    body: TokenSetupView(onSaved: () => Navigator.of(context).pop()),
  );
}

/// Explains how to make the read-only token, and stores it.
class TokenSetupView extends ConsumerStatefulWidget {
  const new({this.onSaved, super.key});

  final VoidCallback? onSaved;

  @override
  ConsumerState<TokenSetupView> createState() => _TokenSetupViewState();
}

class _TokenSetupViewState extends ConsumerState<TokenSetupView> {
  final _controller = TextEditingController();
  bool _isSaving = false;

  static const _steps = [
    'Sur github.com, avec ton compte Briz99 : photo de profil, Settings, '
        'Developer settings, Personal access tokens, Fine-grained tokens, '
        'Generate new token.',
    'Expiration : choisis une date après la fin de ta mission, un an au '
        'maximum.',
    'Repository access : Only select repositories, puis fpa-toolkit seul.',
    'Permissions, Repository permissions : Contents en Read-only. Rien '
        'd’autre.',
    'Génère le jeton, copie-le et colle-le ici.',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    await ref.read(dashboardProvider.notifier).saveToken(_controller.text);
    if (!mounted) return;
    setState(() => _isSaving = false);
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Les données viennent de ton dépôt privé fpa-toolkit. L’appli a '
          'besoin d’un jeton GitHub qui permet seulement de lire ce dépôt. À '
          'faire une seule fois :',
        ),
        const SizedBox(height: 12),
        for (final (index, step) in _steps.indexed)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 24, child: Text('${index + 1}.')),
                Expanded(child: Text(step)),
              ],
            ),
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: const InputDecoration(
            labelText: 'Jeton GitHub',
            helperText:
                'Gardé chiffré sur ce téléphone, absent de la sauvegarde',
            helperMaxLines: 2,
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _controller.text.trim().isEmpty || _isSaving
              ? null
              : _save,
          child: Text(_isSaving ? 'Vérification…' : 'Enregistrer'),
        ),
      ],
    ),
  );
}
