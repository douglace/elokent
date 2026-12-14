import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/eloquence_markup_parser.dart';

/// Rend un texte annoté : note de ton, repères de souffle/pause/silence, mots
/// accentués, mode mémorisation (mots-clés) et mise en évidence de boucle.
class EloquenceText extends StatelessWidget {
  const EloquenceText({
    super.key,
    required this.blocks,
    required this.style,
    this.showMarkers = true,
    this.aidLevel,
    this.paragraphSpacing = 24,
    this.blockKeys,
    this.revealKeywords = false,
    this.loopBlockIndex,
  });

  final List<EloquenceBlock> blocks;
  final TextStyle style;
  final bool showMarkers;
  final PromptAidLevel? aidLevel;
  final double paragraphSpacing;
  final List<GlobalKey>? blockKeys;

  /// En mode `PromptAidLevel.keywords`, révèle temporairement tout le texte
  /// (ex. appui prolongé en cas de trou de mémoire).
  final bool revealKeywords;

  /// Indice du bloc actuellement en boucle (si défini).
  final int? loopBlockIndex;

  PromptAidLevel get _effectiveAid =>
      aidLevel ?? (showMarkers ? PromptAidLevel.guided : PromptAidLevel.stage);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++)
          _block(
            context,
            blocks[i],
            blockIndex: i,
            blockKey: blockKeys != null && i < blockKeys!.length
                ? blockKeys![i]
                : null,
          ),
      ],
    );
  }

  Widget _block(
    BuildContext context,
    EloquenceBlock block, {
    required int blockIndex,
    GlobalKey? blockKey,
  }) {
    final palette = context.elokentColors;
    final l10n = AppLocalizations.of(context)!;
    final aid = _effectiveAid;

    if (block is ToneNoteBlock) {
      if (aid == PromptAidLevel.stage) {
        return SizedBox.shrink(key: blockKey);
      }
      return Padding(
        key: blockKey,
        padding: const EdgeInsets.only(bottom: 16, top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 3,
              height: 16,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: palette.readingBrand.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Expanded(
              child: Text(
                l10n.speechTone(block.note),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.readingBrand,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final showEmphasis = aid != PromptAidLevel.stage;
    final showInlineCues = aid == PromptAidLevel.guided;
    final maskToKeywords = aid == PromptAidLevel.keywords && !revealKeywords;
    final baseColor = style.color ?? palette.text;
    final maskedStyle = TextStyle(color: baseColor.withValues(alpha: 0.14));

    final spans = <InlineSpan>[];
    var wordsVisibleInSentence = 2;

    for (final token in (block as ParagraphBlock).tokens) {
      switch (token.type) {
        case EloquenceTokenType.text:
          if (!maskToKeywords) {
            spans.add(TextSpan(text: token.text));
          } else {
            final parts = RegExp(r'(\s+|\S+)').allMatches(token.text);
            for (final part in parts) {
              final piece = part.group(0)!;
              if (piece.trim().isEmpty) {
                spans.add(TextSpan(text: piece));
                continue;
              }
              final visible = wordsVisibleInSentence > 0;
              spans.add(
                TextSpan(
                  text: piece,
                  style: visible ? null : maskedStyle,
                ),
              );
              if (wordsVisibleInSentence > 0) wordsVisibleInSentence--;
              if (RegExp(r'[.!?;:]$').hasMatch(piece)) {
                wordsVisibleInSentence = 2;
              }
            }
          }
        case EloquenceTokenType.emphasis:
          spans.add(
            TextSpan(
              text: token.text,
              style: showEmphasis
                  ? TextStyle(
                      color: palette.readingInk(palette.accent),
                      fontWeight: FontWeight.w800,
                    )
                  : null,
            ),
          );
          if (RegExp(r'[.!?]$').hasMatch(token.text.trim())) {
            wordsVisibleInSentence = 2;
          }
        case EloquenceTokenType.pause:
          if (showInlineCues) {
            spans.add(
              _marker(
                label: l10n.markerPause,
                color: palette.readingBrand,
                symbol: '·',
              ),
            );
          }
        case EloquenceTokenType.silence:
          if (showInlineCues) {
            spans.add(
              _marker(
                label: l10n.markerSilence,
                color: palette.readingInk(palette.warning),
                symbol: '··',
                strong: true,
              ),
            );
          }
        case EloquenceTokenType.breath:
          if (showInlineCues) {
            spans.add(
              _marker(
                label: l10n.markerBreath,
                color: palette.readingInk(palette.success),
                icon: Icons.air_rounded,
              ),
            );
          }
      }
    }

    final isLooped = loopBlockIndex == blockIndex;
    final hasOtherLoop = loopBlockIndex != null && !isLooped;

    Widget content = Text.rich(TextSpan(style: style, children: spans));
    if (isLooped) {
      content = Container(
        padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: palette.readingBrand, width: 3)),
        ),
        child: content,
      );
    } else if (hasOtherLoop) {
      content = Opacity(opacity: 0.32, child: content);
    }

    return Padding(
      padding: EdgeInsets.only(bottom: paragraphSpacing),
      child: KeyedSubtree(key: blockKey, child: content),
    );
  }

  InlineSpan _marker({
    required String label,
    required Color color,
    String? symbol,
    IconData? icon,
    bool strong = false,
  }) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: strong ? 0.22 : 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: color.withValues(alpha: strong ? 0.65 : 0.42),
            width: strong ? 1.25 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
            ] else if (symbol != null) ...[
              Text(
                symbol,
                style: TextStyle(
                  fontFamily: ElokentTheme.bodyFontFamily,
                  fontSize: 13,
                  height: 1,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: ElokentTheme.bodyFontFamily,
                fontSize: 12,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
