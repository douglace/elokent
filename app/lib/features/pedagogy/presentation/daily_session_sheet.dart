import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../speeches/domain/catalog.dart';
import '../../speeches/presentation/speech_labels.dart';
import '../domain/daily_coach.dart';
import '../domain/learning_paths.dart';
import '../domain/pedagogy_models.dart';
import 'pedagogy_sheets.dart';

/// Feuille modale présentant la « Séance guidée 5 min » en 3 étapes claires.
Future<void> showDailySessionSheet(
  BuildContext context, {
  required DailySessionPlan plan,
  required Catalog catalog,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _DailySessionSheet(plan: plan, catalog: catalog),
);

/// Feuille modale détaillant un mini-parcours de 4 discours progressifs.
Future<void> showLearningPathSheet(
  BuildContext context, {
  required LearningPath path,
  required Catalog catalog,
  required Set<String> readSlugs,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _LearningPathSheet(
    path: path,
    catalog: catalog,
    readSlugs: readSlugs,
  ),
);

class _DailySessionSheet extends StatelessWidget {
  const _DailySessionSheet({required this.plan, required this.catalog});

  final DailySessionPlan plan;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;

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
                        Icon(
                          skillIcon(plan.targetSkill),
                          size: 15,
                          color: palette.brand,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Séance guidée · ~5 min',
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
            Text(
              'Ta séance du jour',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              plan.reason,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            _StepCard(
              step: '1',
              duration: '1 min',
              title: plan.warmupTitle,
              subtitle: plan.warmupSubtitle,
              icon: Icons.air_rounded,
              onTap: () {
                Navigator.of(context).pop();
                context.push(plan.warmupRoute);
              },
            ),
            if (plan.tip case final tip?) ...[
              const SizedBox(height: 10),
              _StepCard(
                step: '2',
                duration: '30 s',
                title: 'Conseil : ${tip.title}',
                subtitle: tip.summary,
                icon: Icons.lightbulb_outline_rounded,
                onTap: () {
                  Navigator.of(context).pop();
                  showTipSheet(context, tip, catalog: catalog);
                },
              ),
            ],
            const SizedBox(height: 10),
            _StepCard(
              step: plan.tip != null ? '3' : '2',
              duration: '~3 min',
              title: 'Discours : ${plan.speech.title}',
              subtitle: plan.speech.focusSkills.isNotEmpty
                  ? 'Cap : ${plan.speech.focusSkills.join(' · ')}'
                  : plan.speech.author,
              icon: Icons.play_arrow_rounded,
              highlight: true,
              onTap: () {
                Navigator.of(context).pop();
                context.push('/speeches/${plan.speech.slug}');
              },
            ),
            const SizedBox(height: 18),
            ElokentPrimaryButton(
              expand: true,
              icon: Icons.play_arrow_rounded,
              label: 'Commencer par l’échauffement',
              onPressed: () {
                Navigator.of(context).pop();
                context.push(plan.warmupRoute);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.duration,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.highlight = false,
  });

  final String step;
  final String duration;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    return ElokentSurfaceCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: highlight ? palette.brandStrong : palette.brandSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(
              step,
              style: theme.textTheme.titleSmall?.copyWith(
                color: highlight ? Colors.white : palette.brand,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  duration.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.brand,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
        ],
      ),
    );
  }
}

class _LearningPathSheet extends StatelessWidget {
  const _LearningPathSheet({
    required this.path,
    required this.catalog,
    required this.readSlugs,
  });

  final LearningPath path;
  final Catalog catalog;
  final Set<String> readSlugs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final speeches = path.resolveSpeeches(catalog);
    final done = speeches.where((s) => readSlugs.contains(s.slug)).length;
    final nextSpeech =
        speeches.where((s) => !readSlugs.contains(s.slug)).firstOrNull ??
        speeches.firstOrNull;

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
                    child: Text(
                      '${levelLabel(l10n, path.level)} · $done / ${speeches.length} étapes',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.brand,
                        fontWeight: FontWeight.w800,
                      ),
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
            Text(path.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              path.subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < speeches.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              ElokentSurfaceCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 16,
                onTap: () {
                  Navigator.of(context).pop();
                  context.push('/speeches/${speeches[i].slug}');
                },
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: readSlugs.contains(speeches[i].slug)
                            ? palette.success.withValues(alpha: 0.16)
                            : palette.brandSoft,
                      ),
                      alignment: Alignment.center,
                      child: readSlugs.contains(speeches[i].slug)
                          ? Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: palette.success,
                            )
                          : Text(
                              '${i + 1}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: palette.brand,
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            speeches[i].title,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            speeches[i].focusSkills.isNotEmpty
                                ? speeches[i].focusSkills.take(2).join(' · ')
                                : speeches[i].author,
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
            ],
            if (nextSpeech != null) ...[
              const SizedBox(height: 18),
              ElokentPrimaryButton(
                expand: true,
                icon: Icons.play_arrow_rounded,
                label: done == 0 ? 'Démarrer le parcours' : 'Continuer le parcours',
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push('/speeches/${nextSpeech.slug}');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
