import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';
import '../../teleprompter/presentation/eloquence_text.dart';
import '../data/catalog_providers.dart';
import '../domain/catalog.dart';
import 'speech_labels.dart';
import 'speech_widgets.dart';

class SpeechDetailScreen extends ConsumerWidget {
  const SpeechDetailScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final speech = ref.watch(catalogProvider).valueOrNull?.speech(slug);
    final favorite =
        ref.watch(favoritesProvider).valueOrNull?.contains(slug) ?? false;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (speech != null)
            IconButton(
              tooltip: favorite
                  ? l10n.speechFavoriteRemove
                  : l10n.speechFavoriteAdd,
              onPressed: () => toggleFavorite(ref, slug),
              icon: Icon(
                favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: favorite ? context.elokentColors.accent : null,
              ),
            ),
        ],
      ),
      bottomNavigationBar: speech == null
          ? null
          : BottomAction(
              label: l10n.speechRead,
              icon: Icons.play_arrow_rounded,
              onPressed: () => context.push('/teleprompter/$slug'),
            ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: CatalogBuilder(
            builder: (context, catalog) {
              final speech = catalog.speech(slug);
              return speech == null
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: l10n.speechesNotFound,
                    )
                  : _Body(speech: speech, catalog: catalog);
            },
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.speech, required this.catalog});

  final Speech speech;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final orator = catalog.orator(speech.orator);
    final secondary = theme.textTheme.bodySmall;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TagChip(label: levelLabel(l10n, speech.level)),
        ),
        const SizedBox(height: 10),
        Semantics(
          header: true,
          child: Text(
            speech.title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 28,
              height: 1.15,
            ),
          ),
        ),
        if (speech.titleFr case final translated?) ...[
          const SizedBox(height: 4),
          Text(
            '« $translated »',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (orator == null)
          Text(
            speech.author,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: palette.textSecondary,
              fontWeight: FontWeight.w800,
            ),
          )
        else
          ElokentSurfaceCard(
            padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
            borderRadius: 18,
            onTap: () => context.push('/orators/${orator.slug}'),
            child: Row(
              children: [
                OratorMonogram(orator: orator, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(orator.name, style: theme.textTheme.titleMedium),
                      Text(
                        '${capitalize(orator.role)} · ${orator.country}',
                        style: secondary,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
              ],
            ),
          ),
        if (speech.date != null || speech.isOriginalVersion) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (speech.date case final date?)
                Text(
                  [
                    formatSpeechDate(date),
                    if (speech.place != null) speech.place!,
                  ].join(' · '),
                  style: secondary?.copyWith(fontWeight: FontWeight.w700),
                ),
              if (speech.isOriginalVersion) const VoBadge(long: true),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Text(
          speech.context,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        if (speech.themes.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in speech.themes)
                TagChip(label: capitalize(value)),
            ],
          ),
        ],
        const SizedBox(height: 14),
        SpeechMeta(speech: speech, words: true),
        const SizedBox(height: 16),
        ElokentSurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: EloquenceText(
            blocks: EloquenceMarkupParser.parse(speech.content),
            paragraphSpacing: 16,
            style: theme.textTheme.bodyLarge!.copyWith(height: 1.65),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (speech.excerpt || speech.fullTextUrl != null)
                Row(
                  children: [
                    if (speech.excerpt)
                      Text(
                        l10n.speechExcerpt,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    const Spacer(),
                    if (speech.fullTextUrl case final url?)
                      TextButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse(url),
                          mode: LaunchMode.externalApplication,
                        ),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(l10n.speechFullText),
                      ),
                  ],
                ),
              Text(
                [
                  l10n.speechLicense(speech.license),
                  if (speech.licenseBasis != null) speech.licenseBasis!,
                ].join(' — '),
                style: secondary,
              ),
              if (speech.sourceLabel case final source?)
                Text(l10n.speechSource(source), style: secondary),
            ],
          ),
        ),
      ],
    );
  }
}
