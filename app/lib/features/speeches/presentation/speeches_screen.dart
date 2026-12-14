import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../diction/data/diction_providers.dart';
import '../../pedagogy/data/pedagogy_providers.dart';
import '../../pedagogy/domain/daily_coach.dart';
import '../../pedagogy/domain/learning_paths.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../../pedagogy/presentation/daily_session_sheet.dart';
import '../data/catalog_providers.dart';
import '../domain/catalog.dart';
import 'filter_sheet.dart';
import 'home_search_sheet.dart';
import 'speech_labels.dart';
import 'speech_widgets.dart';

/// Nombre d'orateurs montrés dans le carrousel avant la carte « Tous ».
const _carouselLimit = 9;

class SpeechesScreen extends ConsumerWidget {
  const SpeechesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = context.elokentColors;

    return Scaffold(
      backgroundColor: palette.background,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark
              ? null
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFE7F2FF),
                    Color(0xFFF3F8FF),
                    Color(0xFFF8FBFF),
                  ],
                  stops: [0.0, 0.38, 1.0],
                ),
        ),
        child: SafeArea(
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
      ),
    );
  }
}

class _Catalogue extends ConsumerWidget {
  const _Catalogue({required this.catalog});

  final Catalog catalog;

  List<Speech> _featuredList(
    List<Speech> list, {
    required Set<String> read,
    required List<String> preferred,
  }) {
    if (list.isEmpty) return const [];
    final first = featuredSpeech(list, read: read, preferred: preferred);
    final result = <Speech>[?first];
    final unread = list.where(
      (s) => s != first && !read.contains(s.slug),
    );
    final preferredUnread = unread.where(
      (s) => s.themes.any(preferred.contains),
    );
    for (final s in [...preferredUnread, ...unread, ...list]) {
      if (result.length >= 4) break;
      if (!result.contains(s)) result.add(s);
    }
    return result;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;
    final filters = ref.watch(speechFiltersProvider);
    final read = ref.watch(readSlugsProvider).valueOrNull ?? const <String>{};
    final favorites =
        ref.watch(favoritesProvider).valueOrNull ?? const <String>{};
    final level =
        ref.watch(selectedLevelProvider) ??
        ref.watch(preferencesProvider).valueOrNull?.initialLevel ??
        Level.beginner;

    final pool = catalog.filter(filters);
    final list = pool.where((speech) => speech.level == level).toList();
    final preferred =
        ref.watch(preferencesProvider).valueOrNull?.themes ?? const <String>[];
    final preferences =
        ref.watch(preferencesProvider).valueOrNull ?? const Preferences();
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
    final twisters = ref.watch(tongueTwistersProvider).valueOrNull ?? const [];
    final tips = ref.watch(tipsProvider).valueOrNull ?? const <Tip>[];
    final dailyPlan = buildDailySessionPlan(
      catalog: catalog,
      twisters: twisters,
      tips: tips,
      sessions: sessions,
      preferences: preferences,
    );
    final featuredItems = _featuredList(list, read: read, preferred: preferred);
    final orators = catalog.oratorsIn(pool, preferred: preferred);

    void setFilters(SpeechFilters value) =>
        ref.read(speechFiltersProvider.notifier).state = value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, floatingNavClearance),
      children: [
        _HomeHeader(
          hasFavorites: favorites.isNotEmpty,
          onSearch: () => showHomeSearchSheet(context, catalog),
          onFavorites: () => context.go('/me'),
          onProfile: () => context.go('/me'),
        ),
        const SizedBox(height: 14),
        _HeroBannerCard(
          onDailySession: dailyPlan == null
              ? null
              : () => showDailySessionSheet(
                  context,
                  plan: dailyPlan,
                  catalog: catalog,
                ),
          onStudio: () => context.push('/studio'),
        ),
        if (featuredItems.isNotEmpty) ...[
          const SizedBox(height: 16),
          _FeaturedCarousel(speeches: featuredItems, catalog: catalog),
        ],
        if (orators.isNotEmpty) ...[
          SectionHeader(
            icon: Icons.workspace_premium_rounded,
            title: l10n.speechesOratorsTitle,
            trailing: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: isDark ? palette.brand : ElokentColors.lightBrand,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(44, 36),
              ),
              onPressed: () => context.go('/orators'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.speechesSeeAll,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isDark ? palette.brand : ElokentColors.lightBrand,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ),
          SizedBox(
            height:
                (164.0 * MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.45))
                    .ceilToDouble(),
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                for (final (index, orator)
                    in orators.take(_carouselLimit).indexed)
                  _OratorPastelCard(
                    index: index,
                    orator: orator,
                    onTap: () => context.push('/orators/${orator.slug}'),
                  ),
                if (orators.length > _carouselLimit)
                  _AllOratorsCard(
                    extraCount: orators.length - _carouselLimit,
                    totalCount: orators.length,
                    onTap: () => context.go('/orators'),
                  ),
              ],
            ),
          ),
        ],
        SectionHeader(
          icon: Icons.check_circle_outline_rounded,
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
              style: OutlinedButton.styleFrom(
                backgroundColor: filters.category == 'ia'
                    ? (isDark ? palette.brand : ElokentColors.lightBrand)
                    : palette.surface,
                foregroundColor: filters.category == 'ia'
                    ? Colors.white
                    : (isDark ? palette.text : ElokentColors.lightText),
                side: BorderSide(
                  color: (isDark ? palette.brand : ElokentColors.lightBrand)
                      .withValues(alpha: filters.category == 'ia' ? 1.0 : 0.45),
                  width: 1.4,
                ),
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              onPressed: () => setFilters(filters.toggleCategory('ia')),
              icon: const Icon(Icons.auto_awesome_rounded, size: 17),
              label: Text(l10n.speechesQuickAi),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: palette.surface,
                foregroundColor: isDark
                    ? palette.text
                    : ElokentColors.lightText,
                side: BorderSide(
                  color: (isDark ? palette.brand : ElokentColors.lightBrand)
                      .withValues(alpha: 0.45),
                  width: 1.4,
                ),
                minimumSize: const Size(48, 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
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
              if (filters.category case final value?)
                _ActiveFilter(
                  label: categoryLabel(l10n, value),
                  onRemove: () => setFilters(filters.toggleCategory(value)),
                ),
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
              if (filters.skill case final value?)
                _ActiveFilter(
                  label: skillLabel(value),
                  onRemove: () => setFilters(filters.toggleSkill(value)),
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
              Icon(Icons.graphic_eq_rounded, size: 17, color: palette.brand),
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
        const SectionHeader(
          icon: Icons.route_rounded,
          title: 'Parcours guidés',
        ),
        SizedBox(
          height:
              (152.0 * MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.45))
                  .ceilToDouble(),
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final path in curatedLearningPaths)
                _LearningPathCard(
                  path: path,
                  catalog: catalog,
                  readSlugs: read,
                  onTap: () => showLearningPathSheet(
                    context,
                    path: path,
                    catalog: catalog,
                    readSlugs: read,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.speechesFooter,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// En-tête de marque Elokent + boutons circulaires Recherche, Favoris et Profil.
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.hasFavorites,
    required this.onSearch,
    required this.onFavorites,
    required this.onProfile,
  });

  final bool hasFavorites;
  final VoidCallback onSearch;
  final VoidCallback onFavorites;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: isDark ? palette.brandSoft : ElokentColors.lightBrandSoft,
            border: Border.all(
              color: palette.brand.withValues(alpha: isDark ? 0.45 : 0.22),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: ElokentColors.lightBrand.withValues(alpha: 0.14),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: const ExcludeSemantics(child: EloMascot(size: 32)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'elokent',
                style: TextStyle(
                  fontFamily: ElokentTheme.displayFontFamily,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                  letterSpacing: -0.6,
                  color: isDark ? palette.text : ElokentColors.lightBrandStrong,
                ),
              ),
              Text(
                l10n.speechesTagline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: palette.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
        _HeaderCircleButton(
          icon: Icons.search_rounded,
          tooltip: l10n.speechesSearchTooltip,
          onTap: onSearch,
        ),
        const SizedBox(width: 8),
        _HeaderCircleButton(
          icon: hasFavorites
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          iconColor: hasFavorites ? palette.accent : null,
          showDot: hasFavorites,
          tooltip: l10n.speechesFavoritesTooltip,
          onTap: onFavorites,
        ),
        const SizedBox(width: 8),
        _HeaderCircleButton(
          icon: Icons.person_rounded,
          tooltip: l10n.speechesProfileTooltip,
          onTap: onProfile,
        ),
      ],
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  const _HeaderCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor,
    this.showDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? iconColor;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: palette.surface,
          shape: const CircleBorder(),
          elevation: 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: palette.border.withValues(alpha: isDark ? 0.8 : 0.7),
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF172B40).withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 20, color: iconColor ?? palette.text),
                  if (showDot)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: palette.accent,
                          border: Border.all(color: palette.surface, width: 1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bannière Hero éditoriale : « Ta voix, ton rythme. » + accès Séance 5 min & Studio.
class _HeroBannerCard extends StatelessWidget {
  const _HeroBannerCard({this.onDailySession, this.onStudio});

  final VoidCallback? onDailySession;
  final VoidCallback? onStudio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      constraints: const BoxConstraints(minHeight: 146),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: palette.surface,
        border: Border.all(
          color: isDark ? palette.border : Colors.white.withValues(alpha: 0.9),
          width: 1.5,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1679D5).withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22.5),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/home_hero_banner.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (_, _, _) => DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [palette.surface, palette.brandSoft],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: isDark
                        ? [
                            palette.surface.withValues(alpha: 0.96),
                            palette.surface.withValues(alpha: 0.84),
                            palette.surface.withValues(alpha: 0.42),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.96),
                            Colors.white.withValues(alpha: 0.80),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                    stops: const [0.0, 0.52, 0.82],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.78,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    WaveHeadline(
                      start: l10n.speechesHeadlineStart,
                      word: l10n.speechesHeadlineWord,
                      end: l10n.speechesHeadlineEnd,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.speechesHeroSubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                        height: 1.3,
                      ),
                    ),
                    if (onDailySession != null || onStudio != null) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (onDailySession != null)
                            Material(
                              color: palette.brandSoft,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: onDailySession,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.bolt_rounded,
                                        size: 14,
                                        color: palette.brand,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          'Séance guidée · 5 min',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: palette.brand,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          if (onStudio != null)
                            Material(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: onStudio,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: palette.brand.withValues(
                                        alpha: 0.4,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_note_rounded,
                                        size: 14,
                                        color: palette.brand,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Studio',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: palette.text,
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carrousel swipeable de cartes « À LIRE MAINTENANT » avec indicateurs points.
class _FeaturedCarousel extends StatefulWidget {
  const _FeaturedCarousel({required this.speeches, required this.catalog});

  final List<Speech> speeches;
  final Catalog catalog;

  @override
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void didUpdateWidget(covariant _FeaturedCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_page >= widget.speeches.length) {
      _page = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final cardHeight = (188.0 * textScale.clamp(1.0, 1.55)).ceilToDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: cardHeight,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.speeches.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) => _FeaturedSlideCard(
              speech: widget.speeches[index],
              catalog: widget.catalog,
            ),
          ),
        ),
        if (widget.speeches.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.speeches.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: i == _page ? 20 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: i == _page
                        ? palette.brand
                        : palette.brand.withValues(alpha: 0.25),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FeaturedSlideCard extends StatelessWidget {
  const _FeaturedSlideCard({required this.speech, required this.catalog});

  final Speech speech;
  final Catalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final orator = catalog.orator(speech.orator);
    const onBrand = Colors.white;
    final soft = onBrand.withValues(alpha: 0.90);
    final year = speech.date != null && speech.date!.length >= 4
        ? speech.date!.substring(0, 4)
        : null;
    final authorLine = year == null ? speech.author : '${speech.author} ($year)';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: ElokentColors.lightBrandStrong,
        boxShadow: [
          BoxShadow(
            color: ElokentColors.lightBrandStrong.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => context.push('/speeches/${speech.slug}'),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/featured_card_bg.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  errorBuilder: (_, _, _) => const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          ElokentColors.lightBrand,
                          ElokentColors.lightBrandStrong,
                        ],
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xF0084DA0),
                        Color(0xD80A3C7E),
                        Color(0x55082140),
                      ],
                      stops: [0.0, 0.58, 1.0],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 16, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.menu_book_rounded,
                                    size: 13,
                                    color: onBrand,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.speechesReadNow.toUpperCase(),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: onBrand,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  speech.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: onBrand,
                                    fontSize: 21,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    if (orator != null) ...[
                                      OratorAvatar(
                                        orator: orator,
                                        size: 24,
                                        borderWidth: 1.5,
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    Expanded(
                                      child: Text(
                                        authorLine,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: soft,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SpeechMeta(speech: speech, color: soft, words: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Semantics(
                        button: true,
                        label: l10n.speechesReadNowButton,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 4,
                          shadowColor: Colors.black.withValues(alpha: 0.35),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () =>
                                context.push('/speeches/${speech.slug}'),
                            child: Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ElokentColors.lightBrandSoft,
                                  width: 3,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                size: 32,
                                color: ElokentColors.lightBrandStrong,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Palette pastel douce cyclique pour les cartes Grands orateurs.
const _oratorCardTints = [
  (bg: Color(0xFFE4F2FF), badge: Color(0xFF38A5E0)),
  (bg: Color(0xFFE3F5EC), badge: Color(0xFF28A16E)),
  (bg: Color(0xFFFBEAF0), badge: Color(0xFF3B82C4)),
  (bg: Color(0xFFFDF2E0), badge: Color(0xFFE5A41B)),
  (bg: Color(0xFFEFEAFF), badge: Color(0xFF8B63D8)),
];

class _OratorPastelCard extends StatelessWidget {
  const _OratorPastelCard({
    required this.index,
    required this.orator,
    required this.onTap,
  });

  final int index;
  final Orator orator;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;
    final tint = _oratorCardTints[index % _oratorCardTints.length];
    final cardColor = isDark
        ? Color.alphaBlend(
            tint.badge.withValues(alpha: 0.14),
            palette.surface,
          )
        : tint.bg;

    return Semantics(
      button: true,
      label: '${orator.name}, ${orator.lifespan}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Material(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Container(
              width: 108,
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? palette.border
                      : Colors.white.withValues(alpha: 0.75),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 66,
                    width: double.infinity,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: OratorAvatar(
                            orator: orator,
                            size: 56,
                            borderColor: Colors.white,
                            borderWidth: 2,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tint.badge,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: cardColor,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              orator.initials,
                              style: const TextStyle(
                                fontFamily: ElokentTheme.bodyFontFamily,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    orator.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: palette.text,
                      height: 1.18,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    orator.lifespan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      color: palette.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AllOratorsCard extends StatelessWidget {
  const _AllOratorsCard({
    required this.extraCount,
    required this.totalCount,
    required this.onTap,
  });

  final int extraCount;
  final int totalCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: isDark ? palette.surface : ElokentColors.lightBrandSoft,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          width: 108,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: palette.brand.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.surface,
                  border: Border.all(
                    color: palette.brand.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  '+$extraCount',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: palette.brand,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.speechesAllOrators,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: palette.text,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.speechesVoices(totalCount),
                maxLines: 1,
                style: theme.textTheme.labelSmall?.copyWith(fontSize: 10.5),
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

class _LearningPathCard extends StatelessWidget {
  const _LearningPathCard({
    required this.path,
    required this.catalog,
    required this.readSlugs,
    required this.onTap,
  });

  final LearningPath path;
  final Catalog catalog;
  final Set<String> readSlugs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final speeches = path.resolveSpeeches(catalog);
    final done = speeches.where((s) => readSlugs.contains(s.slug)).length;

    return Container(
      width: 232,
      margin: const EdgeInsets.only(right: 12),
      child: ElokentSurfaceCard(
        padding: const EdgeInsets.all(14),
        borderRadius: 20,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  skillIcon(path.focusSkill),
                  size: 16,
                  color: palette.brand,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${levelLabel(l10n, path.level)} · $done/${speeches.length}',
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
            const SizedBox(height: 8),
            Text(
              path.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                path.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
