import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final minutes =
        ref.watch(preferencesProvider).valueOrNull?.dailyMinutes ?? 5;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ElokentLogoLockup(symbolSize: 30),
                  ),
                ),
                const SizedBox(width: 12),
                _DailyGoalPill(minutes: minutes),
              ],
            ),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              _DailyRoutineHeroCard(
                tagline: l10n.appTagline,
                subtitle: l10n.homeDailyRoutineSubtitle(minutes),
                ctaLabel: l10n.homeStartSession,
                onStart: () => context.push('/teleprompter/demo'),
              ),
              const SizedBox(height: 22),
              Text(
                'Accès rapide',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: palette.textSecondary,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 10),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _QuickAccessCard(
                        icon: Icons.auto_stories_rounded,
                        iconColor: isDark ? palette.brand : palette.brandStrong,
                        iconBackground: isDark
                            ? palette.brand.withValues(alpha: 0.16)
                            : palette.brandSoft,
                        title: 'Parcours vocal',
                        subtitle: '4 niveaux guidés',
                        onTap: () => context.go('/academy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickAccessCard(
                        icon: Icons.edit_note_rounded,
                        iconColor: isDark
                            ? palette.accent
                            : const Color(0xFFB45309),
                        iconBackground: palette.accent.withValues(
                          alpha: isDark ? 0.18 : 0.16,
                        ),
                        title: 'Mon prompteur',
                        subtitle: 'Répéter un texte',
                        onTap: () => context.go('/studio'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _QuoteOfTheDayCard(
                eyebrow: l10n.homeQuoteOfTheDay,
                quote: '« On naît poète, on devient orateur. »',
                author: 'Cicéron',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyGoalPill extends StatelessWidget {
  const _DailyGoalPill({required this.minutes});

  final int minutes;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: palette.border.withValues(alpha: isDark ? 0.7 : 0.9),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF172B40).withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 15,
            color: palette.brand,
          ),
          const SizedBox(width: 5),
          Text(
            '$minutes min / j',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyRoutineHeroCard extends StatelessWidget {
  const _DailyRoutineHeroCard({
    required this.tagline,
    required this.subtitle,
    required this.ctaLabel,
    required this.onStart,
  });

  final String tagline;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF23415D), Color(0xFF1A3248)]
              : const [Color(0xFFF1F8FF), Color(0xFFDCEEFF)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: palette.brand.withValues(alpha: isDark ? 0.28 : 0.16),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.26)
                : palette.brandStrong.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? palette.surface.withValues(alpha: 0.72)
                            : Colors.white.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: palette.accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'ROUTINE DU JOUR',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 10.5,
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? palette.brand
                                  : palette.brandStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tagline,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? palette.surface.withValues(alpha: 0.45)
                      : Colors.white.withValues(alpha: 0.78),
                  border: Border.all(
                    color: isDark
                        ? palette.brand.withValues(alpha: 0.25)
                        : Colors.white,
                    width: 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: const EloMascot(
                  size: 50,
                  expression: EloExpression.encouraging,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _RoutineStepChip(icon: Icons.air_rounded, label: 'Respire'),
              _RoutineStepChip(
                icon: Icons.record_voice_over_rounded,
                label: 'Articule',
              ),
              _RoutineStepChip(
                icon: Icons.menu_book_rounded,
                label: 'Déclame',
              ),
            ],
          ),
          const SizedBox(height: 18),
          ElokentPrimaryButton(
            label: ctaLabel,
            icon: Icons.play_arrow_rounded,
            expand: true,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _RoutineStepChip extends StatelessWidget {
  const _RoutineStepChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark
            ? palette.surface.withValues(alpha: 0.55)
            : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isDark ? palette.brand : palette.brandStrong,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;

    return ElokentSurfaceCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: palette.textSecondary.withValues(alpha: 0.7),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuoteOfTheDayCard extends StatelessWidget {
  const _QuoteOfTheDayCard({
    required this.eyebrow,
    required this.quote,
    required this.author,
  });

  final String eyebrow;
  final String quote;
  final String author;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;

    return ElokentSurfaceCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            right: 12,
            top: 6,
            child: ExcludeSemantics(
              child: Icon(
                Icons.format_quote_rounded,
                size: 52,
                color: palette.brandSoft.withValues(
                  alpha: isDark ? 0.3 : 0.75,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 3.5,
                    decoration: BoxDecoration(
                      color: palette.brand,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          eyebrow,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: isDark ? palette.brand : palette.brandStrong,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          quote,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            height: 1.32,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              width: 14,
                              height: 2.5,
                              decoration: BoxDecoration(
                                color: palette.accent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(author, style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
