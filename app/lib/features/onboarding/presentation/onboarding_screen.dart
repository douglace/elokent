import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/data/local_database.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../speeches/domain/catalog.dart';
import '../../speeches/presentation/speech_labels.dart';
import '../../speeches/presentation/speech_widgets.dart';

/// Monogrammes affichés autour d'Élo sur l'écran de bienvenue.
const _wall = [
  ('VH', Color(0xFF1679D5)),
  ('JJ', Color(0xFFC2551F)),
  ('AL', Color(0xFF26253B)),
  ('MC', Color(0xFF16835F)),
  ('FD', Color(0xFF0752A4)),
  ('LM', Color(0xFFB45309)),
  ('MG', Color(0xFF7C3AED)),
  ('OG', Color(0xFFBE185D)),
];

/// Premier lancement : bienvenue, niveau, puis thèmes et VO.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _steps = 3;

  int _step = 0;
  Level? _level;
  final _themes = <String>[];
  bool _originalVersion = false;
  bool _saving = false;
  bool _saveFailed = false;

  /// Enregistre les choix faits jusqu'ici ; le routeur ouvre ensuite Discours.
  /// « Passer » garde le niveau déjà choisi et ignore le reste.
  Future<void> _save({required bool skipped}) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref
          .read(localStoreProvider)
          .savePreferences(
            Preferences(
              initialLevel: _level ?? Level.beginner,
              themes: skipped ? const [] : List.unmodifiable(_themes),
              originalVersion: !skipped && _originalVersion,
            ),
          );
      if (mounted) ref.invalidate(preferencesProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(preferencesProvider);
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) setState(() => _step--);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: preferences.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _storageError(context, error),
                data: (_) => _flow(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _storageError(BuildContext context, Object error) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          error is LocalDatabaseInUse
              ? l10n.onboardingStorageInUse
              : l10n.onboardingStorageError,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => ref.invalidate(preferencesProvider),
          child: Text(l10n.onboardingRetry),
        ),
      ],
    );
  }

  Widget _flow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final last = _step == _steps - 1;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: _step == 0
                    ? null
                    : IconButton(
                        tooltip: l10n.onboardingBack,
                        onPressed: _saving
                            ? null
                            : () => setState(() => _step--),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
              ),
              Expanded(
                child: Semantics(
                  label: l10n.onboardingStep(_step + 1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _steps; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _step ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i <= _step ? palette.brand : palette.border,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              TextButton(
                onPressed: _saving ? null : () => _save(skipped: true),
                child: Text(l10n.onboardingSkip),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: switch (_step) {
              0 => _welcome(context),
              1 => _levels(context),
              _ => _tastes(context),
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            children: [
              if (_saveFailed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.onboardingSaveError,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.error,
                    ),
                  ),
                ),
              ElokentPrimaryButton(
                expand: true,
                isLoading: _saving,
                label: switch (_step) {
                  0 => l10n.onboardingStart,
                  1 => l10n.onboardingContinue,
                  _ =>
                    _themes.isEmpty
                        ? l10n.onboardingGo
                        : l10n.onboardingGoThemes(_themes.length),
                },
                onPressed: _step == 1 && _level == null
                    ? null
                    : last
                    ? () => _save(skipped: false)
                    : () => setState(() => _step++),
              ),
              if (last) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.onboardingNoAccount,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _welcome(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    return [
      const _OratorWall(),
      const SizedBox(height: 20),
      Text(
        l10n.onboardingWelcomeKicker.toUpperCase(),
        style: theme.textTheme.bodySmall?.copyWith(
          color: palette.brand,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
        ),
      ),
      const SizedBox(height: 4),
      WaveHeadline(
        start: l10n.onboardingWelcomeStart,
        word: l10n.onboardingWelcomeWord,
        end: l10n.onboardingWelcomeEnd,
      ),
      const SizedBox(height: 12),
      Text(
        l10n.onboardingWelcomeLead,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: palette.textSecondary,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 20),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icon, title, body) in [
            (
              Icons.menu_book_outlined,
              l10n.onboardingFeatSpeeches,
              l10n.onboardingFeatSpeechesBody,
            ),
            (
              Icons.record_voice_over_outlined,
              l10n.onboardingFeatDiction,
              l10n.onboardingFeatDictionBody,
            ),
            (
              Icons.lock_outline_rounded,
              l10n.onboardingFeatOffline,
              l10n.onboardingFeatOfflineBody,
            ),
          ])
            Expanded(
              child: Column(
                children: [
                  Icon(icon, color: palette.brand),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    ];
  }

  List<Widget> _levels(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      _EloPrompt(
        expression: EloExpression.neutral,
        title: l10n.onboardingLevelTitle,
        body: l10n.onboardingLevelBody,
      ),
      const SizedBox(height: 16),
      for (final (index, level) in Level.values.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _LevelCard(
            number: index + 1,
            level: level,
            selected: _level == level,
            onTap: () => setState(() => _level = level),
          ),
        ),
    ];
  }

  List<Widget> _tastes(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    return [
      _EloPrompt(
        expression: EloExpression.wink,
        title: l10n.onboardingThemesTitle,
        body: l10n.onboardingThemesBody,
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final item in Catalog.themes)
            FilterChip(
              selected: _themes.contains(item),
              avatar: _themes.contains(item) ? null : Icon(themeIcon(item)),
              label: Text(capitalize(item)),
              onSelected: (on) =>
                  setState(() => on ? _themes.add(item) : _themes.remove(item)),
            ),
        ],
      ),
      const SizedBox(height: 16),
      ElokentSurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(Icons.translate_rounded, color: palette.brand),
          title: Text(l10n.voTitle, style: theme.textTheme.titleMedium),
          subtitle: Text(l10n.voBody, style: theme.textTheme.bodySmall),
          value: _originalVersion,
          onChanged: (value) => setState(() => _originalVersion = value),
        ),
      ),
    ];
  }
}

/// Élo entouré de monogrammes de grands orateurs.
class _OratorWall extends StatelessWidget {
  const _OratorWall();

  @override
  Widget build(BuildContext context) {
    const side = 4;
    Widget column(Iterable<(String, Color)> items) => Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (initials, color) in items)
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Text(
              initials,
              style: TextStyle(
                fontFamily: ElokentTheme.displayFontFamily,
                fontWeight: FontWeight.w600,
                fontSize: 15,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Color.lerp(color, Colors.white, 0.55)
                    : color,
              ),
            ),
          ),
      ],
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: 208,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            column(_wall.take(side)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 28),
              child: EloMascot(
                size: 112,
                expression: EloExpression.encouraging,
              ),
            ),
            column(_wall.skip(side)),
          ],
        ),
      ),
    );
  }
}

class _EloPrompt extends StatelessWidget {
  const _EloPrompt({
    required this.expression,
    required this.title,
    required this.body,
  });

  final EloExpression expression;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: EloMascot(size: 64, expression: expression)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleLarge),
              ),
              const SizedBox(height: 4),
              Text(body, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

/// Une carte par niveau, avec une vraie phrase à lire à voix haute.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.number,
    required this.level,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final Level level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final (sample, by) = switch (level) {
      Level.beginner => (
        l10n.onboardingSampleBeginner,
        l10n.onboardingSampleBeginnerBy,
      ),
      Level.intermediate => (
        l10n.onboardingSampleIntermediate,
        l10n.onboardingSampleIntermediateBy,
      ),
      Level.advanced => (
        l10n.onboardingSampleAdvanced,
        l10n.onboardingSampleAdvancedBy,
      ),
      Level.expert => (
        l10n.onboardingSampleExpert,
        l10n.onboardingSampleExpertBy,
      ),
    };

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: selected ? palette.brandSoft : palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? palette.brand : palette.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? palette.brandStrong
                            : palette.brandSoft,
                        shape: BoxShape.circle,
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : Text(
                              '$number',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: palette.text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        levelLabel(l10n, level),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    Icon(
                      Icons.graphic_eq_rounded,
                      size: 16,
                      color: palette.brand,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.onboardingLevelWpm(levelWpm[level]!),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '« $sample »',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: palette.text,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(by, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
