import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/catalog_providers.dart';
import '../domain/catalog.dart';
import 'speech_labels.dart';

/// Espace à laisser en bas d'un écran d'onglet, sous la barre flottante.
const floatingNavClearance = 112.0;

/// Affiche [builder] une fois le catalogue chargé, sinon l'attente ou l'erreur.
class CatalogBuilder extends ConsumerWidget {
  const CatalogBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, Catalog catalog) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ref
        .watch(catalogProvider)
        .when(
          data: (catalog) => builder(context, catalog),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => EmptyState(
            icon: Icons.cloud_off_outlined,
            title: l10n.speechesLoadError,
            actionLabel: l10n.speechesRetry,
            onAction: () => ref.invalidate(catalogProvider),
          ),
        );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 36, color: palette.textSecondary),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          if (body != null) ...[
            const SizedBox(height: 4),
            Text(
              body!,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// Mot souligné d'une vague orange, signature des grands titres.
class WaveHeadline extends StatelessWidget {
  const WaveHeadline({
    super.key,
    required this.start,
    required this.word,
    required this.end,
  });

  final String start;
  final String word;
  final String end;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final style = Theme.of(context).textTheme.headlineMedium?.copyWith(
      fontSize: 30,
      height: 1.15,
      color: palette.text,
    );
    return Semantics(
      header: true,
      label: '$start$word$end',
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: start),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: CustomPaint(
                foregroundPainter: _WavePainter(palette.accent),
                child: Text(word, style: style?.copyWith(color: palette.brand)),
              ),
            ),
            TextSpan(text: end),
          ],
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final y = size.height - 1;
    final step = size.width / 6;
    final path = Path()..moveTo(0, y);
    for (var i = 0; i < 6; i++) {
      path.quadraticBezierTo(
        step * i + step / 2,
        y + (i.isEven ? -5 : 5),
        step * (i + 1),
        y,
      );
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => oldDelegate.color != color;
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Pastille ronde aux initiales de l'orateur, teintée selon sa région.
class OratorMonogram extends StatelessWidget {
  const OratorMonogram({super.key, required this.orator, this.size = 56});

  final Orator orator;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = regionColor(context, orator.region);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.alphaBlend(
          color.withValues(alpha: 0.16),
          context.elokentColors.surface,
        ),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 2),
      ),
      child: ExcludeSemantics(
        child: Text(
          orator.initials,
          style: TextStyle(
            fontFamily: ElokentTheme.displayFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: size * 0.36,
            color: color,
          ),
        ),
      ),
    );
  }
}

class VoBadge extends StatelessWidget {
  const VoBadge({super.key, this.long = false});

  final bool long;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.elokentColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        long ? l10n.speechVoLong : l10n.speechVoBadge,
        semanticsLabel: l10n.speechVoLong,
        style: TextStyle(
          fontFamily: ElokentTheme.bodyFontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: palette.warning,
        ),
      ),
    );
  }
}

/// Étiquette non interactive (thème, rôle, région, niveau).
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: palette.brandSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: Theme.of(context).brightness == Brightness.dark
              ? palette.text
              : palette.brandStrong,
        ),
      ),
    );
  }
}

/// Durée, vitesse conseillée et nombre de mots d'un discours.
class SpeechMeta extends StatelessWidget {
  const SpeechMeta({
    super.key,
    required this.speech,
    this.color,
    this.words = false,
  });

  final Speech speech;
  final Color? color;
  final bool words;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tint = color ?? context.elokentColors.textSecondary;
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: tint, fontWeight: FontWeight.w700);
    Widget item(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: tint),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
    );
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        item(
          Icons.schedule_rounded,
          durationLabel(l10n, speech.durationSeconds),
        ),
        item(Icons.graphic_eq_rounded, l10n.teleprompterWpmLabel(speech.wpm)),
        if (words)
          item(Icons.text_fields_rounded, l10n.speechWords(speech.words)),
        if (speech.isOriginalVersion) const VoBadge(),
      ],
    );
  }
}

class SpeechCard extends ConsumerWidget {
  const SpeechCard({super.key, required this.speech, required this.catalog});

  final Speech speech;
  final Catalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final orator = catalog.orator(speech.orator);
    final read =
        ref.watch(readSlugsProvider).valueOrNull?.contains(speech.slug) ??
        false;
    final favorite =
        ref.watch(favoritesProvider).valueOrNull?.contains(speech.slug) ??
        false;

    return ElokentSurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
      onTap: () => context.push('/speeches/${speech.slug}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (orator != null)
            OratorMonogram(orator: orator, size: 44)
          else
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: palette.brandSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 20,
                color: palette.brand,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(speech.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  speech.titleFr == null
                      ? speech.author
                      : '${speech.author} · ${speech.titleFr}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: SpeechMeta(speech: speech)),
                    if (read) ...[
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: palette.success,
                        semanticLabel: l10n.speechDone,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: favorite
                ? l10n.speechFavoriteRemove
                : l10n.speechFavoriteAdd,
            onPressed: () => toggleFavorite(ref, speech.slug),
            icon: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorite ? palette.accent : palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Parcours des quatre niveaux : un rond par niveau, relié au suivant.
class LevelPath extends StatelessWidget {
  const LevelPath({
    super.key,
    required this.selected,
    required this.progress,
    required this.onSelected,
  });

  final Level selected;

  /// Pour chaque niveau : (discours lus, discours disponibles).
  final Map<Level, (int, int)> progress;
  final ValueChanged<Level> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;

    return ElokentSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
      child: Stack(
        children: [
          Positioned(
            top: 21,
            left: 0,
            right: 0,
            child: FractionallySizedBox(
              widthFactor: 0.75,
              child: Container(height: 3, color: palette.border),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final level in Level.values)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final (read, total) = progress[level] ?? (0, 0);
                      final isSelected = level == selected;
                      final done = total > 0 && read >= total;
                      final fill = isSelected
                          ? palette.brandStrong
                          : done
                          ? palette.success
                          : palette.surface;
                      final onFill = isSelected || done
                          ? Colors.white
                          : palette.textSecondary;
                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label:
                            '${levelLabel(l10n, level)}, ${l10n.levelProgress(read, total)}',
                        excludeSemantics: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => onSelected(level),
                          child: Column(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: fill,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? palette.brandSoft
                                        : done
                                        ? palette.success
                                        : palette.border,
                                    width: isSelected ? 4 : 2,
                                  ),
                                ),
                                child: done && !isSelected
                                    ? Icon(
                                        Icons.check_rounded,
                                        size: 20,
                                        color: onFill,
                                      )
                                    : Text(
                                        '${level.index + 1}',
                                        style: TextStyle(
                                          fontFamily:
                                              ElokentTheme.displayFontFamily,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 17,
                                          color: onFill,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  levelLabel(l10n, level),
                                  maxLines: 1,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? palette.text
                                        : palette.textSecondary,
                                  ),
                                ),
                              ),
                              Text(
                                '$read/$total',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sélecteur à segments compact (langue, tri).
class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.semanticLabel,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: palette.brandSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (value, label) in options)
              Semantics(
                button: true,
                selected: value == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelected(value),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: 40,
                      minWidth: 44,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: value == selected
                          ? palette.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: value == selected
                            ? (isDark ? palette.text : palette.brandStrong)
                            : palette.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bouton principal sur toute la largeur, utilisé en bas des fiches.
class BottomAction extends StatelessWidget {
  const BottomAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: ElokentPrimaryButton(
            label: label,
            icon: icon,
            expand: true,
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}
