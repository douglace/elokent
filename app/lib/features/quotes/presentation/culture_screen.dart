import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';

/// Vue Citations & Astuces intégrée dans l'onglet Académie (`CDC.md` §4).
class CultureOverviewView extends StatelessWidget {
  const CultureOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final items = [
      (
        Icons.format_quote_rounded,
        'Citations & mode Déclamer',
        'Travaille ton intention et ta musicalité en 15 à 30 secondes (Phase 2).',
      ),
      (
        Icons.lightbulb_outline_rounded,
        'Fiches pratiques d\'éloquence',
        'Erreurs fréquentes, bons réflexes et discours d\'application (Phase 2).',
      ),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final (icon, title, subtitle) = items[index];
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
            title: Text(title),
            subtitle: Text(subtitle),
          ),
        );
      },
    );
  }
}
