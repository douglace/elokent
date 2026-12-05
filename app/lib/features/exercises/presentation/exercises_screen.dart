import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = [
      (Icons.record_voice_over_outlined, l10n.exercisesTongueTwisters),
      (Icons.air_outlined, l10n.exercisesBreathing),
      (Icons.timer_outlined, l10n.exercisesImprovisation),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.exercisesTitle)),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final (icon, label) = items[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
              title: Text(label),
              subtitle: const Text('Module planifié en Phase 3'),
            ),
          );
        },
      ),
    );
  }
}
