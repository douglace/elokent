import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/eloquence_markup_parser.dart';

/// Rend un texte annoté : note de ton, repères de pause et mots accentués.
class EloquenceText extends StatelessWidget {
  const EloquenceText({
    super.key,
    required this.blocks,
    required this.style,
    this.showMarkers = true,
    this.paragraphSpacing = 24,
  });

  final List<EloquenceBlock> blocks;
  final TextStyle style;
  final bool showMarkers;
  final double paragraphSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final block in blocks) _block(context, block)],
    );
  }

  Widget _block(BuildContext context, EloquenceBlock block) {
    final palette = context.elokentColors;
    final l10n = AppLocalizations.of(context)!;
    if (block is ToneNoteBlock) {
      if (!showMarkers) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 16, top: 8),
        child: Text(
          l10n.speechTone(block.note),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: palette.brand,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    final spans = <InlineSpan>[];
    for (final token in (block as ParagraphBlock).tokens) {
      switch (token.type) {
        case EloquenceTokenType.text:
          spans.add(TextSpan(text: token.text));
        case EloquenceTokenType.emphasis:
          spans.add(
            TextSpan(
              text: token.text,
              style: showMarkers
                  ? TextStyle(
                      color: palette.accent,
                      fontWeight: FontWeight.w800,
                    )
                  : null,
            ),
          );
        case EloquenceTokenType.pause:
          if (showMarkers) spans.add(_marker(l10n.markerPause, palette.brand));
        case EloquenceTokenType.silence:
          if (showMarkers) {
            spans.add(_marker(l10n.markerSilence, palette.brand));
          }
        case EloquenceTokenType.breath:
          if (showMarkers) {
            spans.add(_marker(l10n.markerBreath, palette.success));
          }
      }
    }

    return Padding(
      padding: EdgeInsets.only(bottom: paragraphSpacing),
      child: Text.rich(TextSpan(style: style, children: spans)),
    );
  }

  InlineSpan _marker(String label, Color color) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: ElokentTheme.bodyFontFamily,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ),
    );
  }
}
