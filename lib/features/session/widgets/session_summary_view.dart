import 'package:material_ui/material_ui.dart';
import 'package:trading_cafe_revision/features/session/session_state.dart';

/// End of session (or nothing to review).
class SessionSummaryView extends StatelessWidget {
  const new({required this.session, super.key});

  final SessionState session;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final message = session.isEmpty
        ? 'Rien à réviser pour l’instant.'
        : 'Séance terminée : ${session.correct} bonnes réponses sur '
              '${session.answered}.';
    return Padding(
      padding: const EdgeInsetsDirectional.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Les éléments ratés reviendront dans 10 minutes, les autres plus '
            'tard selon ta mémoire.',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Terminer'),
          ),
        ],
      ),
    );
  }
}
