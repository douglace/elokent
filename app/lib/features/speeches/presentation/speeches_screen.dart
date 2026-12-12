import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/catalog_providers.dart';
import '../domain/catalog.dart';
import 'filter_sheet.dart';
import 'speech_labels.dart';
import 'speech_widgets.dart';

/// Nombre d'orateurs montrés dans le carrousel avant la carte « Tous ».
const _carouselLimit = 9;

class SpeechesScreen extends ConsumerWidget {
  const SpeechesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: CatalogBuilder(
              builder: (context, catalog) => _Catalogue(catalog: catalog),
            ),
          ),
        ),
      ),
    );
  }
}

class _Catalogue extends ConsumerWidget {
  const _Catalogue({required this.catalog});

  final Catalog catalog;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final filters = ref.watch(speechFiltersProvider);
    final read = ref.watch(readSlugsProvider).valueOrNull ?? const <String>{};
    final level =
        ref.watch(selectedLevelProvider) ??
        ref.watch(preferencesProvider).valueOrNull?.initialLevel ??
        Level.beginner;

    final pool = catalog.filter(filters);
    final list = pool.where((speech) => speech.level == level).toList();
    final preferred =
        ref.watch(preferencesProvider).valueOrNull?.themes ?? const <String>[];
    final featured = featuredSpeech(list, read: read, preferred: preferred);
    final orators = catalog.oratorsIn(pool, preferred: preferred);

    void setFilters(SpeechFilters value) =>
        ref.read(speechFiltersProvider.notifier).state = value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, floatingNavClearance),
      children: [
        WaveHeadline(
          start: l10n.speechesHeadlineStart,
          word: l10n.speechesHeadlineWord,
          end: l10n.speechesHeadlineEnd,
        ),
        if (featured != null) ...[
          const SizedBox(height: 18),
          _FeaturedCard(speech: featured),
        ],
        SectionHeader(
          title: l10n.speechesOratorsTitle,
          trailing: TextButton(
            onPressed: () => context.push('/orators'),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.speechesSeeAll),
                const Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 128,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final orator in orators.take(_carouselLimit))
                _CarouselItem(
                  onTap: () => context.push('/orators/${orator.slug}'),
                  avatar: OratorMonogram(orator: orator),
                  title: orator.name,
                  subtitle: orator.lifespan,
                ),
              if (orators.length > _carouselLimit)
                _CarouselItem(
                  onTap: () => context.push('/orators'),
                  avatar: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: palette.brandSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '+${orators.length - _carouselLimit}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: palette.brand,
                      ),
                    ),
                  ),
                  title: l10n.speechesAllOrators,
                  subtitle: l10n.speechesVoices(orators.length),
                ),
            ],
          ),
        ),
        SectionHeader(
          title: l10n.speechesExploreTitle,
          trailing: Text(
            l10n.speechesCount(pool.length),
            style: theme.textTheme.bodySmall,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            SegmentedPill<SpeechLanguage>(
              semanticLabel: l10n.languageLabel,
              selected: filters.language,
              onSelected: (value) => setFilters(filters.withLanguage(value)),
              options: [
                (SpeechLanguage.fr, l10n.languageFr),
                (SpeechLanguage.en, l10n.languageVo),
                (SpeechLanguage.all, l10n.languageAll),
              ],
            ),
            OutlinedButton.icon(
              onPressed: () => showFilterSheet(context),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(
                filters.activeCount == 0
                    ? l10n.filtersButton
                    : '${l10n.filtersButton} · ${filters.activeCount}',
              ),
            ),
          ],
        ),
        if (filters.activeCount > 0) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (filters.theme case final value?)
                _ActiveFilter(
                  label: capitalize(value),
                  onRemove: () => setFilters(filters.toggleTheme(value)),
                ),
              if (filters.era case final value?)
                _ActiveFilter(
                  label: eraLabel(l10n, value),
                  onRemove: () => setFilters(filters.toggleEra(value)),
                ),
              if (filters.region case final value?)
                _ActiveFilter(
                  label: value,
                  onRemove: () => setFilters(filters.toggleRegion(value)),
                ),
              if (filters.role case final value?)
                _ActiveFilter(
                  label: capitalize(value),
                  onRemove: () => setFilters(filters.toggleRole(value)),
                ),
              TextButton(
                onPressed: () => setFilters(filters.cleared()),
                child: Text(l10n.filtersClearAll),
              ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        LevelPath(
          selected: level,
          onSelected: (value) =>
              ref.read(selectedLevelProvider.notifier).state = value,
          progress: {
            for (final value in Level.values)
              value: (
                pool
                    .where((s) => s.level == value && read.contains(s.slug))
                    .length,
                pool.where((s) => s.level == value).length,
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
                  '${levelHint(l10n, level)} · ${l10n.teleprompterWpmLabel(levelWpm[level]!)}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        if (list.isEmpty)
          EmptyState(
            icon: Icons.search_off_rounded,
            title: l10n.speechesEmptyTitle,
            body: l10n.speechesEmptyBody,
            actionLabel: filters.activeCount > 0
                ? l10n.speechesEmptyAction
                : null,
            onAction: () => setFilters(filters.cleared()),
          )
        else
          for (final speech in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SpeechCard(speech: speech, catalog: catalog),
            ),
        const SizedBox(height: 8),
        Text(
          l10n.speechesFooter,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.speech});

  final Speech speech;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    const onBrand = Colors.white;
    final soft = onBrand.withValues(alpha: 0.86);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ElokentColors.lightBrand, ElokentColors.lightBrandStrong],
        ),
        boxShadow: [
          BoxShadow(
            color: ElokentColors.lightBrandStrong.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.speechesReadNow.toUpperCase(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: soft,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            speech.title,
            style: theme.textTheme.titleLarge?.copyWith(
              color: onBrand,
              fontSize: 23,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            speech.author,
            style: theme.textTheme.bodyMedium?.copyWith(color: soft),
          ),
          const SizedBox(height: 12),
          SpeechMeta(speech: speech, color: soft, words: true),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: onBrand,
                foregroundColor: ElokentColors.lightBrandStrong,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => context.push('/speeches/${speech.slug}'),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(l10n.speechesReadNowButton),
            ),
          ),
        ],
      ),
    );
  }
}

class _CarouselItem extends StatelessWidget {
  const _CarouselItem({
    required this.onTap,
    required this.avatar,
    required this.title,
    required this.subtitle,
  });

  final VoidCallback onTap;
  final Widget avatar;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          width: 88,
          child: Column(
            children: [
              const SizedBox(height: 4),
              avatar,
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: context.elokentColors.text,
                  height: 1.2,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveFilter extends StatelessWidget {
  const _ActiveFilter({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InputChip(
      label: Text(label),
      onDeleted: onRemove,
      deleteButtonTooltipMessage: l10n.filtersRemove(label),
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
