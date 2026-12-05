import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/generated/app_localizations.dart';

class SpeechesScreen extends StatelessWidget {
  const SpeechesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final levels = [
      (l10n.levelBeginner, 'Textes courts (30 s – 1 min) · Souffle & articulation'),
      (l10n.levelIntermediate, 'Storytelling & pauses · 1 à 2 min 30'),
      (l10n.levelAdvanced, 'Plaidoyers & contrastes · 2 à 4 min'),
      (l10n.levelExpert, 'Grands discours classiques · 3 à 6 min+'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.speechesTitle)),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: levels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final (title, subtitle) = levels[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              title: Text(title),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/teleprompter/demo'),
            ),
          );
        },
      ),
    );
  }
}
