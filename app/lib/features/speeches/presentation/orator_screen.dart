import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/catalog.dart';
import 'speech_labels.dart';
import 'speech_widgets.dart';

class OratorScreen extends StatelessWidget {
  const OratorScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CatalogBuilder(builder: _body),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Catalog catalog) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final orator = catalog.orator(slug);
    if (orator == null) {
      return EmptyState(
        icon: Icons.person_off_outlined,
        title: l10n.speechesNotFound,
      );
    }
    final speeches = catalog.speechesOf(slug);
    final accent = regionColor(context, orator.region);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: palette.border),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  accent.withValues(alpha: 0.14),
                  palette.surface,
                ),
                palette.surface,
              ],
            ),
          ),
          child: Column(
            children: [
              OratorMonogram(orator: orator, size: 92),
              const SizedBox(height: 14),
              Text(
                orator.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 4),
              Text(
                '${orator.lifespan} · ${orator.country}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TagChip(label: capitalize(orator.role)),
                  TagChip(label: orator.region),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          orator.bio,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
        ),
        SectionHeader(
          title: l10n.oratorSpeechesTitle,
          trailing: Text(
            '${speeches.length}',
            style: theme.textTheme.bodySmall,
          ),
        ),
        for (final speech in speeches)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SpeechCard(speech: speech, catalog: catalog),
          ),
      ],
    );
  }
}
