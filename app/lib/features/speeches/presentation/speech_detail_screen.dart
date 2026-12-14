import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../pedagogy/data/pedagogy_providers.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../../pedagogy/presentation/pedagogy_sheets.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';
import '../../teleprompter/presentation/eloquence_text.dart';
import '../audio/speech_audio.dart';
import '../data/catalog_providers.dart';
import '../domain/catalog.dart';
import 'speech_audio_sheet.dart';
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
              tooltip: 'Échauffement souffle',
              onPressed: () => context.push('/practice/breathing'),
              icon: const Icon(Icons.air_rounded),
            ),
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

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.speech, required this.catalog});

  final Speech speech;
  final Catalog catalog;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  bool _showRhetoric = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final speech = widget.speech;
    final catalog = widget.catalog;
    final orator = catalog.orator(speech.orator);
    final secondary = theme.textTheme.bodySmall;
    final tips = ref.watch(tipsProvider).valueOrNull ?? const <Tip>[];
    final tip = tipForSpeech(speech, tips);
    final practiceCount =
        ref.watch(speechPracticeCountsProvider).valueOrNull?[speech.slug] ?? 0;
    final blocks = EloquenceMarkupParser.parse(speech.content);
    final movements = _showRhetoric
        ? analyzeSpeechRhetoric(speech)
        : const <RhetoricMovement>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TagChip(label: levelLabel(l10n, speech.level)),
            if (speech.isAi) const AiBadge(long: true),
            if (practiceCount > 0)
              TagChip(
                label: practiceCount == 1
                    ? 'Lu 1 fois'
                    : 'Lu $practiceCount fois',
              ),
          ],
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
        if (speech.hasAudio && audioEnabled) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.headphones_rounded),
            label: const Text('Écouter et répéter'),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => SpeechAudioSheet(speech: speech),
            ),
          ),
        ],
        if (speech.focusSkills.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.school_outlined, size: 17, color: palette.brand),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Ce que tu vas travailler',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: palette.brand,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in speech.focusSkills)
                _FocusSkillChip(
                  tag: tag,
                  onTap: () => showTechniqueSheet(
                    context,
                    tag,
                    catalog: catalog,
                    currentSpeechSlug: speech.slug,
                  ),
                ),
            ],
          ),
        ],
        if (tip != null) ...[
          const SizedBox(height: 14),
          ElokentSurfaceCard(
            padding: const EdgeInsets.all(14),
            borderRadius: 18,
            onTap: () => showTipSheet(context, tip, catalog: catalog),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: palette.brandSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 20,
                    color: palette.brand,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Le conseil avant de lire',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.brand,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(tip.title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 3),
                      Text(
                        tip.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: secondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
              ],
            ),
          ),
        ],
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
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                _showRhetoric ? 'Décryptage rhétorique' : 'Texte annoté',
                style: theme.textTheme.titleSmall,
              ),
            ),
            FilterChip(
              avatar: Icon(
                Icons.auto_stories_rounded,
                size: 16,
                color: _showRhetoric ? Colors.white : palette.brand,
              ),
              label: const Text('Décryptage'),
              selected: _showRhetoric,
              selectedColor: palette.brandStrong,
              labelStyle: theme.textTheme.labelMedium?.copyWith(
                color: _showRhetoric ? Colors.white : palette.text,
                fontWeight: FontWeight.w700,
              ),
              onSelected: (value) => setState(() => _showRhetoric = value),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ElokentSurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: _showRhetoric
              ? _RhetoricAnnotatedBody(
                  blocks: blocks,
                  movements: movements,
                  style: theme.textTheme.bodyLarge!.copyWith(height: 1.65),
                )
              : EloquenceText(
                  blocks: blocks,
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
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    l10n.speechComplete,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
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

class _FocusSkillChip extends StatelessWidget {
  const _FocusSkillChip({required this.tag, required this.onTap});

  final String tag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final guide = guideForFocusSkill(tag);

    return Material(
      color: palette.brandSoft.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(skillIcon(guide.skill), size: 15, color: palette.brand),
              const SizedBox(width: 6),
              Text(
                capitalize(tag),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: palette.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RhetoricAnnotatedBody extends StatelessWidget {
  const _RhetoricAnnotatedBody({
    required this.blocks,
    required this.movements,
    required this.style,
  });

  final List<EloquenceBlock> blocks;
  final List<RhetoricMovement> movements;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    var paragraphIdx = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final block in blocks)
          if (block is ToneNoteBlock)
            EloquenceText(
              blocks: [block],
              paragraphSpacing: 8,
              style: style,
            )
          else
            Builder(
              builder: (context) {
                final movement = paragraphIdx < movements.length
                    ? movements[paragraphIdx]
                    : null;
                paragraphIdx++;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (movement != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 8, top: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: palette.brandSoft.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: palette.brand.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movement.label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: palette.brand,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              movement.explanation,
                              style: theme.textTheme.bodySmall,
                            ),
                            if (movement.devices.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  for (final device in movement.devices)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.accent.withValues(
                                          alpha: 0.16,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        device,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: palette.text,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    EloquenceText(
                      blocks: [block],
                      paragraphSpacing: 16,
                      style: style,
                    ),
                  ],
                );
              },
            ),
      ],
    );
  }
}
