import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../quotes/presentation/culture_screen.dart';

class SpeechesScreen extends StatelessWidget {
  const SpeechesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.elokentColors;
    final levels = [
      (
        l10n.levelBeginner,
        'Textes courts (30 s – 1 min) · Souffle & articulation',
        palette.success,
      ),
      (
        l10n.levelIntermediate,
        'Storytelling & pauses · 1 à 2 min 30',
        palette.brand,
      ),
      (
        l10n.levelAdvanced,
        'Plaidoyers & contrastes · 2 à 4 min',
        palette.brandStrong,
      ),
      (
        l10n.levelExpert,
        'Grands discours classiques · 3 à 6 min+',
        palette.warning,
      ),
    ];

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.academyTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.academySpeechesTab),
              Tab(text: l10n.academyCultureTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: levels.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final (title, subtitle, accentColor) = levels[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    leading: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: accentColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(title),
                    subtitle: Text(subtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/teleprompter/demo'),
                  ),
                );
              },
            ),
            const CultureOverviewView(),
          ],
        ),
      ),
    );
  }
}
