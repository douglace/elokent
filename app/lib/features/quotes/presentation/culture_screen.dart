import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_surface_card.dart';

/// Vue Citations & Astuces intégrée dans l'onglet Académie (`CDC.md` §4).
class CultureOverviewView extends StatelessWidget {
  const CultureOverviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final (icon, title, subtitle) = items[index];
            return ElokentSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.brandSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: palette.brandStrong),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(subtitle, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
