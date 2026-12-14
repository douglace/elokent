import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../speeches/presentation/speech_labels.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../data/diction_providers.dart';
import '../domain/tongue_twister.dart';

String dictionHint(AppLocalizations l10n, Level level) => switch (level) {
  Level.beginner => l10n.dictionHintBeginner,
  Level.intermediate => l10n.dictionHintIntermediate,
  Level.advanced => l10n.dictionHintAdvanced,
  Level.expert => l10n.dictionHintExpert,
};

class DictionScreen extends ConsumerWidget {
  const DictionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ref
                .watch(tongueTwistersProvider)
                .when(
                  data: (twisters) => _List(twisters: twisters),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => EmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: l10n.speechesLoadError,
                    actionLabel: l10n.speechesRetry,
                    onAction: () => ref.invalidate(tongueTwistersProvider),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

class _List extends ConsumerWidget {
  const _List({required this.twisters});

  final List<TongueTwister> twisters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final worked =
        ref.watch(workedSlugsProvider).valueOrNull ?? const <String>{};
    final level =
        ref.watch(dictionLevelProvider) ??
        ref.watch(preferencesProvider).valueOrNull?.initialLevel ??
        Level.beginner;
    final list = twisters.where((item) => item.level == level).toList();
    final done = list.where((item) => worked.contains(item.slug)).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, floatingNavClearance),
      children: [
        Text(
          l10n.dictionKicker.toUpperCase(),
          style: theme.textTheme.bodySmall?.copyWith(
            color: palette.brand,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        WaveHeadline(
          start: l10n.dictionHeadlineStart,
          word: l10n.dictionHeadlineWord,
          end: l10n.dictionHeadlineEnd,
        ),
        const SizedBox(height: 14),
        const _ActiveWorkshopsStrip(),
        const SizedBox(height: 16),
        LevelPath(
          selected: level,
          onSelected: (value) =>
              ref.read(dictionLevelProvider.notifier).state = value,
          progress: {
            for (final value in Level.values)
              value: (
                twisters
                    .where((t) => t.level == value && worked.contains(t.slug))
                    .length,
                twisters.where((t) => t.level == value).length,
              ),
          },
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
          child: Row(
            children: [
              Icon(Icons.graphic_eq_rounded, size: 16, color: palette.brand),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${l10n.dictionProgress(done, list.length)} · ${dictionHint(l10n, level)}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        for (final item in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _TwisterCard(
              twister: item,
              worked: worked.contains(item.slug),
            ),
          ),
      ],
    );
  }
}

class _TwisterCard extends StatelessWidget {
  const _TwisterCard({required this.twister, required this.worked});

  final TongueTwister twister;
  final bool worked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final tint = worked ? palette.success : palette.accent;
    return ElokentSurfaceCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push('/diction/${twister.slug}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              worked ? Icons.check_rounded : Icons.record_voice_over_outlined,
              size: 22,
              color: worked ? palette.success : palette.warning,
              semanticLabel: worked ? l10n.dictionWorked : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(twister.text, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  l10n.dictionSound(twister.focus),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Titre court d'une fiche : « Débutant · 2 / 6 ».
String twisterPosition(
  AppLocalizations l10n,
  TongueTwister twister,
  List<TongueTwister> sameLevel,
) => l10n.dictionPosition(
  levelLabel(l10n, twister.level),
  sameLevel.indexOf(twister) + 1,
  sameLevel.length,
);

/// Raccourcis vers les ateliers actifs (souffle, déclamation, improvisation, simulations).
class _ActiveWorkshopsStrip extends StatelessWidget {
  const _ActiveWorkshopsStrip();

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final items = [
      (
        icon: Icons.air_rounded,
        title: 'Souffle',
        subtitle: '4-4-6 · 1 min',
        color: palette.success,
        route: '/practice/breathing',
      ),
      (
        icon: Icons.format_quote_rounded,
        title: 'Déclamer',
        subtitle: '2 intentions',
        color: palette.brand,
        route: '/practice/declaim',
      ),
      (
        icon: Icons.bolt_rounded,
        title: 'Improviser',
        subtitle: 'Chrono 60 s',
        color: palette.accent,
        route: '/practice/improvisation',
      ),
      (
        icon: Icons.theater_comedy_rounded,
        title: 'Simuler',
        subtitle: 'Cas réels',
        color: palette.warning,
        route: '/practice/simulations',
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            SizedBox(
              width: 112,
              child: ElokentSurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                borderRadius: 16,
                onTap: () => context.push(items[i].route),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(items[i].icon, size: 18, color: items[i].color),
                    const SizedBox(height: 6),
                    Text(
                      items[i].title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      items[i].subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
