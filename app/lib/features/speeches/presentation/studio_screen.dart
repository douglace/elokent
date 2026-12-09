import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';

class StudioScreen extends StatelessWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.studioTitle)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              ElokentSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: palette.brandSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.edit_note_rounded,
                            color: palette.brandStrong,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Tes discours personnels',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.studioSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElokentPrimaryButton(
                      label: l10n.studioOpenTeleprompter,
                      icon: Icons.play_arrow_rounded,
                      expand: true,
                      onPressed: () => context.push('/teleprompter/demo'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
