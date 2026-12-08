import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.elokentColors;
    final items = [
      (Icons.record_voice_over_outlined, l10n.exercisesTongueTwisters),
      (Icons.air_rounded, l10n.exercisesBreathing),
      (Icons.timer_outlined, l10n.exercisesImprovisation),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.trainingTitle)),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final (icon, label) = items[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.brandSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: palette.brandStrong),
              ),
              title: Text(label),
              subtitle: const Text('Module planifié en Phase 2'),
            ),
          );
        },
      ),
    );
  }
}
