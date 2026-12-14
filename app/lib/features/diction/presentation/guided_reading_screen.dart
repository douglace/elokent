import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../data/diction_audio.dart';
import '../data/diction_providers.dart';
import '../domain/tongue_twister.dart';
import 'diction_screen.dart';
import 'take_screen.dart';

/// Lecture guidée d'une phrase difficile :
/// 1. Carte « Partition » (son travaillé, exemple audio, syllabes actives et astuce)
/// 2. Parcours guidé en 3 étapes (Écouter → Imiter → S'enregistrer)
/// 3. Console d'entraînement unifiée (vitesse, voix d'Élo, action principale, micro)
/// 4. Navigation secondaire discrète (Précédente / Suivante)
class GuidedReadingScreen extends ConsumerStatefulWidget {
  const GuidedReadingScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<GuidedReadingScreen> createState() =>
      _GuidedReadingScreenState();
}

class _GuidedReadingScreenState extends ConsumerState<GuidedReadingScreen>
    with WidgetsBindingObserver {
  DictionAudio? _audio;
  bool _playingExample = false;
  int _step = 1;
  Timer? _timer;

  /// Indice de la syllabe allumée ; -1 quand le rythme est à l'arrêt.
  int _current = -1;

  bool get _running => _timer != null || _audio != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _running) _stop();
  }

  void _release() {
    _timer?.cancel();
    _timer = null;
    final audio = _audio;
    _audio = null;
    if (audio != null) unawaited(audio.close());
  }

  Future<void> _speak(TongueTwister twister, {required bool practice}) async {
    final audio = ref.read(dictionAudioProvider)();
    setState(() {
      _audio = audio;
      _playingExample = !practice;
    });
    try {
      await audio.play(
        twister,
        ref.read(guidedSpeedProvider),
        (index) {
          if (_audio == audio && index != _current) {
            setState(() => _current = index);
          }
        },
        () {
          if (_audio != audio) return;
          _stop();
          setState(() => _step = practice ? 3 : 2);
          if (practice) unawaited(markTwisterWorked(ref, twister));
        },
      );
    } catch (_) {
      if (!mounted || _audio != audio) return;
      _stop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.dictionAudioError),
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  void _stop() {
    _release();
    setState(() {
      _current = -1;
      _playingExample = false;
    });
  }

  void _start(TongueTwister twister) {
    final step = ref.read(guidedSpeedProvider).step;
    setState(() {
      _current = 0;
      _playingExample = false;
      _timer = Timer.periodic(step, (_) {
        if (_current + 1 < twister.segments.length) {
          setState(() => _current++);
          return;
        }
        _stop();
        setState(() => _step = 3);
        markTwisterWorked(ref, twister);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;
    final twisters = ref.watch(tongueTwistersProvider).valueOrNull ?? const [];
    final twister = twisters
        .where((item) => item.slug == widget.slug)
        .firstOrNull;
    if (twister == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(tongueTwistersProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(
                icon: Icons.search_off_rounded,
                title: l10n.speechesNotFound,
              ),
      );
    }

    final sameLevel = twisters
        .where((item) => item.level == twister.level)
        .toList();
    final index = sameLevel.indexOf(twister);
    final workedSet =
        ref.watch(workedSlugsProvider).valueOrNull ?? const <String>{};
    final worked = workedSet.contains(twister.slug);
    final preferences = ref.watch(preferencesProvider).valueOrNull;
    final voice = preferences?.dictionVoice ?? false;
    final ink = isDark ? palette.brand : palette.brandStrong;
    final speed = ref.watch(guidedSpeedProvider);

    final takes = ref.watch(takesProvider).valueOrNull ?? [];
    final last = takes.where((t) => t.slug == twister.slug).firstOrNull;

    Future<void> studio({bool replay = false}) async {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              TakeScreen(phrase: twister, take: replay ? last : null),
        ),
      );
      if (mounted) setState(() => _step = 1);
    }

    void open(int target) {
      _stop();
      if (target == sameLevel.length) {
        context.pop();
      } else {
        context.pushReplacement('/diction/${sameLevel[target].slug}');
      }
    }

    const readingWidth = 600.0;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        backgroundColor: palette.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          twisterPosition(l10n, twister, sameLevel),
          style: theme.textTheme.titleMedium,
        ),
        actions: [
          if (worked)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: palette.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 15,
                      color: palette.success,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      l10n.dictionWorked,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: palette.success,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _SecondaryNavFooter(
        maxWidth: readingWidth,
        canGoPrevious: index > 0,
        isLast: index >= sameLevel.length - 1,
        previousLabel: l10n.dictionPrevious,
        nextLabel: index < sameLevel.length - 1
            ? l10n.dictionNext
            : l10n.dictionFinish,
        onPrevious: index > 0 ? () => open(index - 1) : null,
        onNext: () => open(index + 1),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: readingWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 16),
            children: [
              // 1. Barre de progression segmentée du niveau
              _LevelSegmentBar(
                items: sameLevel,
                currentIndex: index,
                workedSlugs: workedSet,
              ),
              const SizedBox(height: 12),

              // 2. Carte « Partition » : son, exemple audio, phrase syllabée, astuce
              _PhraseStageCard(
                twister: twister,
                currentSyllable: _current,
                soundLabel: l10n.dictionSound(twister.focus),
                exampleLabel: l10n.dictionExample,
                isPlayingExample: _playingExample,
                isBusy: _running,
                onListenExample: _running
                    ? null
                    : () => _speak(twister, practice: false),
              ),
              const SizedBox(height: 12),

              // 3. Stepper pédagogique en 3 étapes
              _PracticeStepper(currentStep: _step),
              const SizedBox(height: 10),

              // 4. Console d'entraînement unifiée
              ElokentSurfaceCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Sélecteur de vitesse pleine largeur
                    Semantics(
                      label: l10n.dictionSpeedLabel,
                      child: _SpeedSelectorBar(
                        selected: speed,
                        options: [
                          (GuidedSpeed.slow, l10n.dictionSpeedSlow),
                          (GuidedSpeed.normal, l10n.dictionSpeedNormal),
                          (GuidedSpeed.fast, l10n.dictionSpeedFast),
                        ],
                        onSelected: (value) {
                          if (_running) _stop();
                          ref.read(guidedSpeedProvider.notifier).state = value;
                        },
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Toggle Voix d'Élo aux couleurs Elokent (pas vert iOS)
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: preferences == null || _running
                          ? null
                          : () => updatePreferences(
                              ref,
                              preferences.copyWith(dictionVoice: !voice),
                            ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: voice
                                    ? palette.brandSoft
                                    : palette.background,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.record_voice_over_rounded,
                                size: 17,
                                color: voice ? ink : palette.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.dictionVoice,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: voice,
                              activeThumbColor: Colors.white,
                              activeTrackColor: palette.brand,
                              inactiveThumbColor: Colors.white,
                              inactiveTrackColor: palette.border,
                              trackOutlineColor: const WidgetStatePropertyAll(
                                Colors.transparent,
                              ),
                              onChanged: preferences == null || _running
                                  ? null
                                  : (value) => updatePreferences(
                                      ref,
                                      preferences.copyWith(dictionVoice: value),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Action principale unique de l'écran
                    ElokentPrimaryButton(
                      expand: true,
                      icon: _running
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded,
                      label: _running
                          ? l10n.dictionStop
                          : voice
                          ? l10n.dictionTogether
                          : l10n.dictionStart,
                      onPressed: _running
                          ? _stop
                          : voice
                          ? () => _speak(twister, practice: true)
                          : () => _start(twister),
                    ),

                    const SizedBox(height: 8),

                    // Actions vocales secondaires alignées
                    Row(
                      children: [
                        Expanded(
                          child: _SecondaryActionTile(
                            icon: Icons.mic_none_rounded,
                            label: 'S’enregistrer',
                            highlighted: _step == 3,
                            onTap: _running ? null : () => studio(),
                          ),
                        ),
                        if (last != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SecondaryActionTile(
                              icon: Icons.headphones_rounded,
                              label: 'Se réécouter',
                              highlighted: false,
                              onTap: _running
                                  ? null
                                  : () => studio(replay: true),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fine barre de progression par phrase dans le niveau courant.
class _LevelSegmentBar extends StatelessWidget {
  const _LevelSegmentBar({
    required this.items,
    required this.currentIndex,
    required this.workedSlugs,
  });

  final List<TongueTwister> items;
  final int currentIndex;
  final Set<String> workedSlugs;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: i == currentIndex ? 6 : 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: i == currentIndex
                    ? palette.brand
                    : workedSlugs.contains(items[i].slug)
                    ? palette.success.withValues(alpha: 0.7)
                    : palette.border,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Carte « Partition » mettant la phrase au centre de l'attention, avec son
/// bouton d'écoute modèle et l'astuce de prononciation intégrée.
class _PhraseStageCard extends StatelessWidget {
  const _PhraseStageCard({
    required this.twister,
    required this.currentSyllable,
    required this.soundLabel,
    required this.exampleLabel,
    required this.isPlayingExample,
    required this.isBusy,
    required this.onListenExample,
  });

  final TongueTwister twister;
  final int currentSyllable;
  final String soundLabel;
  final String exampleLabel;
  final bool isPlayingExample;
  final bool isBusy;
  final VoidCallback? onListenExample;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final isDark = theme.brightness == Brightness.dark;
    final ink = isDark ? palette.brand : palette.brandStrong;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: currentSyllable >= 0
              ? palette.brand.withValues(alpha: 0.55)
              : palette.border,
          width: currentSyllable >= 0 ? 1.5 : 1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1679D5).withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // En-tête : son travaillé + écoute de l'exemple
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 0),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    soundLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: palette.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Material(
                  color: isPlayingExample
                      ? palette.brand
                      : palette.brandSoft.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(999),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onListenExample,
                    child: Opacity(
                      opacity: isBusy && !isPlayingExample ? 0.45 : 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPlayingExample
                                  ? Icons.graphic_eq_rounded
                                  : Icons.volume_up_rounded,
                              size: 15,
                              color: isPlayingExample ? Colors.white : ink,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              exampleLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: isPlayingExample ? Colors.white : ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Texte syllabé en Fredoka
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Semantics(
              label: twister.text,
              excludeSemantics: true,
              child: _SyllableText(twister: twister, current: currentSyllable),
            ),
          ),

          // Pied de carte : astuce de prononciation intégrée
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 11),
            decoration: BoxDecoration(
              color: palette.brandSoft.withValues(alpha: isDark ? 0.25 : 0.42),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(27),
              ),
              border: Border(
                top: BorderSide(color: palette.border.withValues(alpha: 0.65)),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 17,
                    color: palette.brand,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    twister.tip,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.text,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Indicateur horizontal sobre des 3 étapes (Écouter → Pratiquer → S'enregistrer).
class _PracticeStepper extends StatelessWidget {
  const _PracticeStepper({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final steps = const [
      (1, 'Écouter'),
      (2, 'Pratiquer'),
      (3, 'Ma voix'),
    ];

    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < steps.length; i++)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i == 0
                              ? Colors.transparent
                              : currentStep >= steps[i].$1
                              ? palette.brand
                              : palette.border,
                        ),
                      ),
                      _StepDot(
                        number: steps[i].$1,
                        active: currentStep == steps[i].$1,
                        done: currentStep > steps[i].$1,
                        theme: theme,
                        palette: palette,
                      ),
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i == steps.length - 1
                              ? Colors.transparent
                              : currentStep > steps[i].$1
                              ? palette.brand
                              : palette.border,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    steps[i].$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: currentStep == steps[i].$1
                          ? palette.brand
                          : currentStep > steps[i].$1
                          ? palette.success
                          : palette.textSecondary,
                      fontWeight: currentStep == steps[i].$1
                          ? FontWeight.w800
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.number,
    required this.active,
    required this.done,
    required this.theme,
    required this.palette,
  });

  final int number;
  final bool active;
  final bool done;
  final ThemeData theme;
  final ElokentPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active
            ? palette.brand
            : done
            ? palette.success.withValues(alpha: 0.16)
            : palette.surface,
        border: Border.all(
          color: active
              ? palette.brand
              : done
              ? palette.success
              : palette.border,
          width: active ? 1.5 : 1,
        ),
      ),
      child: done
          ? Icon(Icons.check_rounded, size: 14, color: palette.success)
          : Text(
              '$number',
              style: theme.textTheme.labelSmall?.copyWith(
                color: active ? Colors.white : palette.textSecondary,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
    );
  }
}

/// Sélecteur de vitesse aligné sur toute la largeur de la console.
class _SpeedSelectorBar extends StatelessWidget {
  const _SpeedSelectorBar({
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final GuidedSpeed selected;
  final List<(GuidedSpeed, String)> options;
  final ValueChanged<GuidedSpeed> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? palette.background : palette.brandSoft.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final (value, label) in options)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelected(value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  constraints: const BoxConstraints(minHeight: 38),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected == value
                        ? palette.brand
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: selected == value && !isDark
                        ? [
                            BoxShadow(
                              color: palette.brand.withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selected == value
                          ? Colors.white
                          : palette.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bouton secondaire propre et symétrique pour S'enregistrer / Se réécouter.
class _SecondaryActionTile extends StatelessWidget {
  const _SecondaryActionTile({
    required this.icon,
    required this.label,
    required this.highlighted,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final ink = theme.brightness == Brightness.light
        ? palette.brandStrong
        : palette.brand;

    return Material(
      color: highlighted
          ? palette.brandSoft.withValues(alpha: 0.7)
          : palette.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.45 : 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: highlighted ? palette.brand : palette.border,
                width: highlighted ? 1.4 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: ink),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w800,
                    ),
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

/// Barre inférieure discrète : navigation Précédente / Suivante sans concurrencer
/// le bouton primaire d'entraînement.
class _SecondaryNavFooter extends StatelessWidget {
  const _SecondaryNavFooter({
    required this.maxWidth,
    required this.canGoPrevious,
    required this.isLast,
    required this.previousLabel,
    required this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final double maxWidth;
  final bool canGoPrevious;
  final bool isLast;
  final String previousLabel;
  final String nextLabel;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final ink = theme.brightness == Brightness.light
        ? palette.brandStrong
        : palette.brand;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ink,
                        side: BorderSide(color: palette.border),
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: onPrevious,
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                      label: Text(
                        previousLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.brandSoft,
                        foregroundColor: ink,
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: onNext,
                      iconAlignment: IconAlignment.end,
                      icon: Icon(
                        isLast
                            ? Icons.check_rounded
                            : Icons.chevron_right_rounded,
                        size: 20,
                      ),
                      label: Text(
                        nextLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800),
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

/// La phrase en très grand (Fredoka) : les syllabes d'un mot restent ensemble,
/// séparées par un point médian discret.
class _SyllableText extends StatelessWidget {
  const _SyllableText({required this.twister, required this.current});

  final TongueTwister twister;
  final int current;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final style = TextStyle(
      fontFamily: ElokentTheme.displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 31,
      height: 1.32,
    );
    final idle = current < 0;
    final activeColor = Theme.of(context).brightness == Brightness.light
        ? palette.brandStrong
        : palette.brand;

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final word in twister.words)
          Text.rich(
            TextSpan(
              style: style,
              children: [
                for (final (position, segment) in word.indexed) ...[
                  if (position > 0)
                    TextSpan(
                      text: '·',
                      style: TextStyle(
                        color: palette.textSecondary.withValues(alpha: 0.38),
                      ),
                    ),
                  TextSpan(
                    text: twister.segments[segment],
                    style: TextStyle(
                      color: idle || segment < current
                          ? palette.text
                          : segment == current
                          ? activeColor
                          : palette.textSecondary,
                      backgroundColor: segment == current
                          ? palette.brandSoft
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
