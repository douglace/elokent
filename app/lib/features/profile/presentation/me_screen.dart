import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../diction/data/diction_providers.dart';
import '../../diction/presentation/take_screen.dart';
import '../../pedagogy/domain/daily_coach.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../../speeches/data/catalog_providers.dart';
import '../../speeches/domain/catalog.dart';
import '../../speeches/presentation/speech_labels.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../../studio/data/studio_providers.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';
import '../../teleprompter/presentation/eloquence_text.dart';

enum _Library { favorites, read }

const _sample =
    '> [Ton : calme et posé]\n'
    'Avant même le premier mot, [pause] il y a le **silence**. [respire]';

class MeScreen extends ConsumerStatefulWidget {
  const MeScreen({super.key});

  @override
  ConsumerState<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends ConsumerState<MeScreen> {
  _Library _tab = _Library.favorites;

  /// Copie les réglages en JSON : aucun fichier, aucune permission.
  Future<void> _export(Preferences preferences) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(
        text: const JsonEncoder.withIndent('  ').convert(preferences.toJson()),
      ),
    );
    messenger.showSnackBar(SnackBar(content: Text(l10n.meExportDone)));
  }

  Future<void> _wipe() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        title: Text(l10n.meWipeTitle),
        content: Text(l10n.meWipeBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.meWipeCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: context.elokentColors.error,
            ),
            child: Text(l10n.meWipeConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(localStoreProvider).clearUserData();
    ref
      ..invalidate(preferencesProvider)
      ..invalidate(sessionsProvider)
      ..invalidate(takesProvider)
      ..invalidate(favoritesProvider)
      ..invalidate(selectedLevelProvider)
      ..invalidate(dictionLevelProvider);
    messenger.showSnackBar(SnackBar(content: Text(l10n.meWipeDone)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final preferences =
        ref.watch(preferencesProvider).valueOrNull ?? const Preferences();
    final catalog = ref.watch(catalogProvider).valueOrNull;
    final twisters = ref.watch(tongueTwistersProvider).valueOrNull ?? const [];
    final read = ref.watch(readSlugsProvider).valueOrNull ?? const <String>{};
    final worked =
        ref.watch(workedSlugsProvider).valueOrNull ?? const <String>{};
    final favorites =
        ref.watch(favoritesProvider).valueOrNull ?? const <String>{};
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
    final userSpeeches =
        ref.watch(userSpeechesProvider).valueOrNull ?? const <UserSpeech>[];
    final seconds = sessions
        .where((session) => session.status == SessionStatus.completed)
        .fold(0, (total, session) => total + session.activeSeconds);
    final skillCounts = computeSkillCounts(sessions, catalog: catalog);
    final speeches = catalog?.speeches ?? const <Speech>[];
    final shown = speeches
        .where(
          (speech) => (_tab == _Library.favorites ? favorites : read).contains(
            speech.slug,
          ),
        )
        .toList();

    void save(Preferences value) => updatePreferences(ref, value);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                16,
                20,
                floatingNavClearance,
              ),
              children: [
                _Hero(
                  level: preferences.initialLevel,
                  minutes: (seconds / 60).round(),
                  read: read.length,
                  speeches: speeches.length,
                  worked: worked.length,
                  twisters: twisters.length,
                ),
                const SizedBox(height: 20),
                const TakeLibrary(),
                const SizedBox(height: 12),
                Center(
                  child: SegmentedPill<_Library>(
                    semanticLabel: l10n.meLibraryLabel,
                    selected: _tab,
                    onSelected: (value) => setState(() => _tab = value),
                    options: [
                      (
                        _Library.favorites,
                        '${l10n.meTabFavorites} · ${favorites.length}',
                      ),
                      (_Library.read, '${l10n.meTabRead} · ${read.length}'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (shown.isEmpty)
                  EmptyState(
                    icon: _tab == _Library.favorites
                        ? Icons.favorite_border_rounded
                        : Icons.menu_book_outlined,
                    title: _tab == _Library.favorites
                        ? l10n.meFavoritesEmptyTitle
                        : l10n.meReadEmptyTitle,
                    body: _tab == _Library.favorites
                        ? l10n.meFavoritesEmptyBody
                        : l10n.meReadEmptyBody,
                  )
                else
                  for (final speech in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SpeechCard(speech: speech, catalog: catalog!),
                    ),
                const SectionHeader(
                  icon: Icons.insights_rounded,
                  title: 'Mes 6 compétences',
                ),
                _SkillProgressCard(counts: skillCounts),
                const SizedBox(height: 12),
                ElokentSurfaceCard(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 18,
                  onTap: () => context.push('/studio'),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: palette.brandSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.edit_note_rounded,
                          color: palette.brand,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Studio · Mes discours',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              userSpeeches.isEmpty
                                  ? 'Écris, importe et répète tes propres textes'
                                  : userSpeeches.length == 1
                                  ? '1 discours personnel sur cet appareil'
                                  : '${userSpeeches.length} discours personnels sur cet appareil',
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
                if (sessions.any(
                  (s) =>
                      s.status == SessionStatus.completed &&
                      (s.kind == SessionKind.lesson ||
                          s.kind == SessionKind.studio),
                )) ...[
                  const SizedBox(height: 12),
                  _RepetitionJournalCard(
                    sessions: sessions,
                    catalog: catalog,
                    userSpeeches: userSpeeches,
                  ),
                ],
                SectionHeader(
                  title: l10n.meTeleprompterTitle,
                  trailing: Text(
                    l10n.meTeleprompterPreview,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                _TeleprompterPreview(preferences: preferences),
                const SizedBox(height: 10),
                ElokentSurfaceCard(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.format_size_rounded, color: palette.brand),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.meTextSize,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          for (final (size, label) in [
                            (Preferences.fontSizes[0], l10n.meTextSizeNormal),
                            (Preferences.fontSizes[1], l10n.meTextSizeLarge),
                            (Preferences.fontSizes[2], l10n.meTextSizeXLarge),
                          ])
                            _SizeButton(
                              label: label,
                              glyphSize: size * 0.62,
                              selected: preferences.fontSize == size,
                              onTap: () =>
                                  save(preferences.copyWith(fontSize: size)),
                            ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.air_rounded,
                          color: palette.brand,
                        ),
                        title: Text(
                          l10n.meMarks,
                          style: theme.textTheme.titleMedium,
                        ),
                        subtitle: Text(
                          l10n.meMarksBody,
                          style: theme.textTheme.bodySmall,
                        ),
                        value: preferences.showMarks,
                        onChanged: (value) =>
                            save(preferences.copyWith(showMarks: value)),
                      ),
                    ],
                  ),
                ),
                SectionHeader(
                  title: l10n.meLevelTitle,
                  trailing: Text(
                    l10n.meLevelNote,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                LevelPath(
                  selected: preferences.initialLevel,
                  onSelected: (value) {
                    save(preferences.copyWith(initialLevel: value));
                    // Les deux onglets repartent du nouveau niveau.
                    ref
                      ..invalidate(selectedLevelProvider)
                      ..invalidate(dictionLevelProvider);
                  },
                  progress: {
                    for (final value in Level.values)
                      value: (
                        speeches
                            .where(
                              (s) => s.level == value && read.contains(s.slug),
                            )
                            .length,
                        speeches.where((s) => s.level == value).length,
                      ),
                  },
                ),
                const SizedBox(height: 10),
                ElokentSurfaceCard(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(
                      Icons.translate_rounded,
                      color: palette.brand,
                    ),
                    title: Text(
                      l10n.voTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      l10n.voBody,
                      style: theme.textTheme.bodySmall,
                    ),
                    value: preferences.originalVersion,
                    onChanged: (value) =>
                        save(preferences.copyWith(originalVersion: value)),
                  ),
                ),
                SectionHeader(title: l10n.meAppearanceTitle),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedPill<AppTheme>(
                    semanticLabel: l10n.meAppearanceTitle,
                    selected: preferences.theme == AppTheme.dark
                        ? AppTheme.dark
                        : AppTheme.light,
                    onSelected: (value) =>
                        save(preferences.copyWith(theme: value)),
                    options: [
                      (AppTheme.light, l10n.meThemeLight),
                      (AppTheme.dark, l10n.meThemeDark),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElokentSurfaceCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, color: palette.success),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.mePrivacyTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              l10n.mePrivacyBody,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton.icon(
                    onPressed: () => _export(preferences),
                    icon: const Icon(Icons.ios_share_rounded),
                    label: Text(l10n.meExport),
                  ),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: _wipe,
                    style: TextButton.styleFrom(foregroundColor: palette.error),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l10n.meWipe),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.meFooter,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.level,
    required this.minutes,
    required this.read,
    required this.speeches,
    required this.worked,
    required this.twisters,
  });

  final Level level;
  final int minutes;
  final int read;
  final int speeches;
  final int worked;
  final int twisters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    const onBrand = Colors.white;
    final soft = onBrand.withValues(alpha: 0.86);
    final headline = theme.textTheme.headlineMedium?.copyWith(
      fontSize: 30,
      height: 1.15,
      color: onBrand,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ElokentColors.lightBrand, ElokentColors.lightBrandStrong],
        ),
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
                    Text(
                      l10n.meKicker.toUpperCase(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: soft,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      header: true,
                      child: Text(
                        '${l10n.meHeadlineStart}${l10n.meHeadlineWord}${l10n.meHeadlineEnd}',
                        style: headline,
                      ),
                    ),
                  ],
                ),
              ),
              const EloMascot(size: 72, expression: EloExpression.wink),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${l10n.meReaderLevel(levelLabel(l10n, level).toLowerCase())} · ${minutes > 0 ? l10n.meMinutes(minutes) : l10n.meFirstSpeech}',
            style: theme.textTheme.bodyMedium?.copyWith(color: soft),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Ring(
                  value: read,
                  total: speeches,
                  label: l10n.meStatSpeeches,
                  color: ElokentColors.lightAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Ring(
                  value: worked,
                  total: twisters,
                  label: l10n.meStatTwisters,
                  color: ElokentColors.darkSuccess,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({
    required this.value,
    required this.total,
    required this.label,
    required this.color,
  });

  final int value;
  final int total;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    const onBrand = Colors.white;
    return Semantics(
      label: '$label : $value ${l10n.meStatOutOf(total)}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: onBrand.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: total == 0 ? 0 : value / total,
                      strokeWidth: 5,
                      strokeCap: StrokeCap.round,
                      color: color,
                      backgroundColor: onBrand.withValues(alpha: 0.22),
                    ),
                  ),
                  Text(
                    '$value',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: onBrand,
                      fontFamily: ElokentTheme.displayFontFamily,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: onBrand,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    l10n.meStatOutOf(total),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: onBrand.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aperçu du prompteur, toujours sur fond sombre comme le vrai.
class _TeleprompterPreview extends StatelessWidget {
  const _TeleprompterPreview({required this.preferences});

  final Preferences preferences;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ElokentTheme.dark(),
      child: Builder(
        builder: (context) {
          final palette = context.elokentColors;
          return ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(20),
                // Visible aussi quand l'app est elle-même en thème sombre.
                border: Border.all(color: palette.border),
              ),
              child: EloquenceText(
                blocks: EloquenceMarkupParser.parse(_sample),
                showMarkers: preferences.showMarks,
                paragraphSpacing: 16,
                style: TextStyle(
                  fontFamily: ElokentTheme.bodyFontFamily,
                  fontWeight: FontWeight.w600,
                  fontSize: preferences.fontSize * 0.72,
                  height: 1.4,
                  color: palette.text,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SizeButton extends StatelessWidget {
  const _SizeButton({
    required this.label,
    required this.glyphSize,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double glyphSize;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          margin: const EdgeInsets.only(left: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? palette.brandStrong : palette.brandSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'A',
            style: TextStyle(
              fontFamily: ElokentTheme.displayFontFamily,
              fontWeight: FontWeight.w600,
              fontSize: glyphSize,
              color: selected ? Colors.white : palette.text,
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte sobre présentant la pratique répartie sur les 6 compétences d'Elokent.
class _SkillProgressCard extends StatelessWidget {
  const _SkillProgressCard({required this.counts});

  final Map<Skill, int> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final maxCount = counts.values.fold<int>(
      1,
      (best, value) => value > best ? value : best,
    );
    final least = Skill.values.reduce(
      (a, b) => (counts[a] ?? 0) <= (counts[b] ?? 0) ? a : b,
    );
    final total = counts.values.fold<int>(0, (sum, v) => sum + v);

    return ElokentSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < Skill.values.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Builder(
              builder: (context) {
                final skill = Skill.values[i];
                final count = counts[skill] ?? 0;
                final ratio = count == 0
                    ? 0.0
                    : (count / maxCount).clamp(0.08, 1.0);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(skillIcon(skill), size: 16, color: palette.brand),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            skillLabel(skill),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          count == 0
                              ? 'À découvrir'
                              : count == 1
                              ? '1 séance'
                              : '$count séances',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: count == 0
                                ? palette.textSecondary
                                : palette.brand,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 6,
                        color: palette.brand,
                        backgroundColor: palette.border.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          Text(
            total == 0
                ? 'Tes lectures et ateliers feront évoluer chacune de ces 6 compétences.'
                : 'Prochain terrain à explorer : ${skillLabel(least)}.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Journal sobre valorisant la répétition délibérée sur un même discours.
class _RepetitionJournalCard extends StatelessWidget {
  const _RepetitionJournalCard({
    required this.sessions,
    required this.catalog,
    required this.userSpeeches,
  });

  final List<PracticeSession> sessions;
  final Catalog? catalog;
  final List<UserSpeech> userSpeeches;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;

    final grouped = <String, List<PracticeSession>>{};
    for (final s in sessions) {
      if (s.status != SessionStatus.completed) continue;
      if (s.kind != SessionKind.lesson && s.kind != SessionKind.studio) {
        continue;
      }
      grouped.putIfAbsent(s.sourceId, () => []).add(s);
    }

    final entries = grouped.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    final top = entries.take(4).toList();
    if (top.isEmpty) return const SizedBox.shrink();

    String resolveTitle(String sourceId) {
      if (sourceId.startsWith('user:')) {
        final id = sourceId.substring('user:'.length);
        return userSpeeches.where((s) => s.id == id).firstOrNull?.title ??
            'Mon discours';
      }
      return catalog?.speech(sourceId)?.title ?? sourceId;
    }

    String? ratingLabel(int? rating) => switch (rating) {
      1 => 'À retravailler',
      2 => 'En progrès',
      3 => 'À l’aise',
      _ => null,
    };

    return ElokentSurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_rounded, size: 18, color: palette.brand),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Journal de répétitions',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < top.length; i++) ...[
            if (i > 0) Divider(height: 14, color: palette.border),
            Builder(
              builder: (context) {
                final list = [...top[i].value]
                  ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
                final latestRating = ratingLabel(list.last.optionalRating);
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            resolveTitle(top[i].key),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            [
                              list.length == 1
                                  ? '1 répétition'
                                  : '${list.length} répétitions',
                              ?latestRating,
                            ].join(' · '),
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
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
