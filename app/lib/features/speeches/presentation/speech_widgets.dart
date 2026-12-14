import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/catalog_providers.dart';
import '../audio/speech_audio.dart';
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
  const SectionHeader({super.key, required this.title, this.icon, this.trailing});

  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 21, color: palette.text),
            const SizedBox(width: 8),
          ],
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

/// Slugs disposant d'un portrait illustré embarqué hors ligne.
const oratorPortraitSlugs = <String>{
  'olympe-de-gouges',
  'jean-jacques-dessalines',
  'maximilien-robespierre',
  'georges-danton',
  'benjamin-constant',
  'louis-antoine-de-saint-just',
  'louis-joseph-papineau',
  'alphonse-de-lamartine',
  'victor-hugo',
  'jean-jaures',
};

/// Portrait circulaire de l'orateur (avec repli automatique sur [OratorMonogram]).
class OratorAvatar extends StatelessWidget {
  const OratorAvatar({
    super.key,
    required this.orator,
    this.size = 56,
    this.borderColor,
    this.borderWidth = 2,
  });

  final Orator orator;
  final double size;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    if (!oratorPortraitSlugs.contains(orator.slug)) {
      return OratorMonogram(orator: orator, size: size);
    }
    final ring = borderColor ?? Colors.white.withValues(alpha: 0.9);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/orators/${orator.slug}.jpg',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => OratorMonogram(orator: orator, size: size),
        ),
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

class AiBadge extends StatelessWidget {
  const AiBadge({super.key, this.long = false});

  final bool long;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_rounded, size: 11, color: accent),
          const SizedBox(width: 3),
          Text(
            long ? l10n.speechAiLong : l10n.speechAiBadge,
            semanticsLabel: l10n.speechAiLong,
            style: TextStyle(
              fontFamily: ElokentTheme.bodyFontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
              color: accent,
            ),
          ),
        ],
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
        if (speech.hasAudio && audioEnabled) item(Icons.headphones_rounded, 'Audio'),
        if (speech.isAi) const AiBadge(),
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

    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: palette.border.withValues(alpha: isDark ? 0.65 : 0.75),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1679D5).withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.push('/speeches/${speech.slug}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (orator != null)
                  OratorAvatar(orator: orator, size: 48)
                else
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: palette.brandSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 22,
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
                      SpeechMeta(speech: speech, words: true),
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: favorite
                          ? l10n.speechFavoriteRemove
                          : l10n.speechFavoriteAdd,
                      onPressed: () => toggleFavorite(ref, speech.slug),
                      icon: Icon(
                        favorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 21,
                        color: favorite ? palette.accent : palette.textSecondary,
                      ),
                    ),
                    if (read) ...[
                      const SizedBox(height: 4),
                      Icon(
                        Icons.check_circle_rounded,
                        size: 20,
                        color: palette.success,
                        semanticLabel: l10n.speechDone,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Couleur dédiée à chaque étape du parcours de niveaux.
Color _levelNodeColor(Level level, {required bool isDark}) {
  final base = switch (level) {
    Level.beginner => const Color(0xFF1679D5),
    Level.intermediate => const Color(0xFF16835F),
    Level.advanced => const Color(0xFF7C3AED),
    Level.expert => const Color(0xFFEA8C1E),
  };
  return isDark ? Color.lerp(base, Colors.white, 0.25)! : base;
}

/// Parcours des quatre niveaux : un rond coloré par niveau, relié par un dégradé.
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
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: palette.border.withValues(alpha: isDark ? 0.65 : 0.75),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1679D5).withValues(alpha: 0.08),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: 21,
            left: 0,
            right: 0,
            child: FractionallySizedBox(
              widthFactor: 0.74,
              child: Container(
                height: 3.5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    colors: [
                      _levelNodeColor(Level.beginner, isDark: isDark)
                          .withValues(alpha: 0.55),
                      _levelNodeColor(Level.intermediate, isDark: isDark)
                          .withValues(alpha: 0.55),
                      _levelNodeColor(Level.advanced, isDark: isDark)
                          .withValues(alpha: 0.55),
                      _levelNodeColor(Level.expert, isDark: isDark)
                          .withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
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
                      final nodeColor = _levelNodeColor(level, isDark: isDark);
                      final fill = isSelected
                          ? nodeColor
                          : done
                          ? palette.success
                          : palette.surface;
                      final onFill = isSelected || done
                          ? Colors.white
                          : nodeColor;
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
                                        ? nodeColor.withValues(alpha: 0.25)
                                        : done
                                        ? palette.success
                                        : nodeColor.withValues(alpha: 0.65),
                                    width: isSelected ? 4 : 2,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: nodeColor.withValues(
                                              alpha: 0.34,
                                            ),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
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
                                          fontWeight: FontWeight.w700,
                                          fontSize: 18,
                                          color: onFill,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 8),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  levelLabel(l10n, level),
                                  maxLines: 1,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: isSelected
                                        ? palette.text
                                        : nodeColor,
                                  ),
                                ),
                              ),
                              Text(
                                '$read/$total',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 12,
                                  color: palette.textSecondary,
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

/// Sélecteur à segments compact (langue, tri) avec pilule active bleue.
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
          color: isDark
              ? palette.surface
              : palette.brandSoft.withValues(alpha: 0.78),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: palette.border.withValues(alpha: isDark ? 0.8 : 0.6),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (value, label) in options)
              Semantics(
                button: true,
                selected: value == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onSelected(value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    constraints: const BoxConstraints(
                      minHeight: 38,
                      minWidth: 48,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: value == selected
                          ? (isDark ? palette.brand : ElokentColors.lightBrand)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: value == selected
                            ? (isDark ? palette.background : Colors.white)
                            : palette.text,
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
