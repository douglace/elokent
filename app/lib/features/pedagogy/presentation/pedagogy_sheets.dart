import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../speeches/domain/catalog.dart';
import '../../speeches/presentation/speech_labels.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/pedagogy_models.dart';

/// Feuille modale affichant une fiche pédagogique (`content/fr/tips.json`).
Future<void> showTipSheet(
  BuildContext context,
  Tip tip, {
  Catalog? catalog,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _TipSheet(tip: tip, catalog: catalog),
);

/// Feuille modale expliquant une technique oratoire (`focus_skills`) et
/// proposant des discours pour la pratiquer.
Future<void> showTechniqueSheet(
  BuildContext context,
  String focusTag, {
  required Catalog catalog,
  String? currentSpeechSlug,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _TechniqueSheet(
    focusTag: focusTag,
    catalog: catalog,
    currentSpeechSlug: currentSpeechSlug,
  ),
);

class _TipSheet extends StatelessWidget {
  const _TipSheet({required this.tip, this.catalog});

  final Tip tip;
  final Catalog? catalog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final related = catalog == null
        ? const <Speech>[]
        : tip.relatedSpeechSlugs
              .map(catalog!.speech)
              .whereType<Speech>()
              .toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.brandSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(skillIcon(tip.skill), size: 15, color: palette.brand),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${skillLabel(tip.skill)} · ${tip.readMinutes} min',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.brand,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(tip.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              tip.summary,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: palette.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            for (final section in tip.sections) ...[
              ElokentSurfaceCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (section.heading case final heading?) ...[
                      Text(
                        heading,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: palette.brand,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    _SimpleMarkdownBody(text: section.body),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (related.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Pour pratiquer tout de suite',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final speech in related)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ElokentSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    borderRadius: 16,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/speeches/${speech.slug}');
                    },
                    child: Row(
                      children: [
                        Icon(
                          Icons.play_circle_outline_rounded,
                          color: palette.brand,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                speech.title,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                speech.author,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: palette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TechniqueSheet extends StatelessWidget {
  const _TechniqueSheet({
    required this.focusTag,
    required this.catalog,
    this.currentSpeechSlug,
  });

  final String focusTag;
  final Catalog catalog;
  final String? currentSpeechSlug;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final guide = guideForFocusSkill(focusTag);
    final lower = focusTag.toLowerCase();
    final similar = catalog.speeches
        .where(
          (s) =>
              s.slug != currentSpeechSlug &&
              s.focusSkills.any((f) => f.toLowerCase() == lower),
        )
        .take(4)
        .toList();

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          skillIcon(guide.skill),
                          size: 15,
                          color: palette.brand,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            skillLabel(guide.skill),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: palette.text,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              capitalize(guide.label),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              guide.definition,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 14),
            ElokentSurfaceCard(
              padding: const EdgeInsets.all(14),
              borderRadius: 16,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.record_voice_over_rounded,
                    color: palette.brand,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Comment le dire à voix haute',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: palette.brand,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          guide.howToSpeak,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (similar.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Autres discours travaillant cette technique',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final speech in similar)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: ElokentSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    borderRadius: 16,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.push('/speeches/${speech.slug}');
                    },
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                speech.title,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                '${speech.author} · ${levelLabel(l10n, speech.level)}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: palette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Rendu léger du Markdown simple utilisé dans `tips.json` (`**gras**`, `*italique*`, `> citation`, `` `code` ``).
class _SimpleMarkdownBody extends StatelessWidget {
  const _SimpleMarkdownBody({required this.text});

  final String text;

  static final _inline = RegExp(r'(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`)');

  TextSpan _parseLine(String line, TextStyle base, ElokentPalette palette) {
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in _inline.allMatches(line)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: line.substring(cursor, match.start)));
      }
      final raw = match.group(0)!;
      if (raw.startsWith('**') && raw.endsWith('**')) {
        spans.add(
          TextSpan(
            text: raw.substring(2, raw.length - 2),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        );
      } else if (raw.startsWith('*') && raw.endsWith('*')) {
        spans.add(
          TextSpan(
            text: raw.substring(1, raw.length - 1),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      } else if (raw.startsWith('`') && raw.endsWith('`')) {
        spans.add(
          TextSpan(
            text: raw.substring(1, raw.length - 1),
            style: TextStyle(
              color: palette.brand,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      }
      cursor = match.end;
    }
    if (cursor < line.length) {
      spans.add(TextSpan(text: line.substring(cursor)));
    }
    return TextSpan(style: base, children: spans);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final base = theme.textTheme.bodyMedium!.copyWith(height: 1.5);
    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) const SizedBox(height: 6),
          if (lines[i].startsWith('> '))
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: palette.brand, width: 3),
                ),
              ),
              child: Text.rich(
                _parseLine(lines[i].substring(2).trim(), base, palette),
              ),
            )
          else
            Text.rich(_parseLine(lines[i], base, palette)),
        ],
      ],
    );
  }
}
