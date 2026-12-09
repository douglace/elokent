import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_database.dart';
import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'onboarding_scene.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _questionCount = 3;

  final _scroll = ScrollController();
  int _step = 0;
  int _direction = 1;
  int _reaction = 0;
  PracticeGoal _goal = PracticeGoal.general;
  Level _level = Level.beginner;
  int _minutes = 5;
  bool _dark = false;
  bool _saving = false;
  bool _saveFailed = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    if (_saving || step == _step) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    if (step == _questionCount) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _direction = step > _step ? 1 : -1;
      _step = step;
      _reaction++;
      _saveFailed = false;
    });
  }

  void _select(VoidCallback update) {
    if (_saving) return;
    HapticFeedback.selectionClick();
    setState(() {
      update();
      _reaction++;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref
          .read(localStoreProvider)
          .savePreferences(
            Preferences(
              initialLevel: _level,
              dailyMinutes: _minutes,
              goal: _goal,
              theme: _dark ? AppTheme.dark : AppTheme.light,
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

  String _eloMessage(AppLocalizations l10n) => switch (_step) {
    0 => switch (_goal) {
      PracticeGoal.general => l10n.onboardingEloGoalGeneral,
      PracticeGoal.confidence => l10n.onboardingEloGoalConfidence,
      PracticeGoal.diction => l10n.onboardingEloGoalDiction,
      PracticeGoal.speech => l10n.onboardingEloGoalSpeech,
    },
    1 =>
      _level == Level.beginner
          ? l10n.onboardingEloLevelBeginner
          : l10n.onboardingEloLevelIntermediate,
    2 => l10n.onboardingEloPace,
    _ => l10n.onboardingEloReady,
  };

  String _firstSessionPreview(AppLocalizations l10n) => switch (_goal) {
    PracticeGoal.general => l10n.onboardingFirstSessionGeneral(_minutes),
    PracticeGoal.confidence => l10n.onboardingFirstSessionConfidence(_minutes),
    PracticeGoal.diction => l10n.onboardingFirstSessionDiction(_minutes),
    PracticeGoal.speech => l10n.onboardingFirstSessionSpeech(_minutes),
  };

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(preferencesProvider);
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0 && !_saving) {
          _goTo(_step - 1);
        }
      },
      child: Theme(
        data: _dark ? ElokentTheme.dark() : ElokentTheme.light(),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: _dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Builder(
            builder: (context) => Scaffold(
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: preferences.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => _storageError(context, error),
                      data: (_) => _flow(context),
                    ),
                  ),
                ),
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
    final current = (_step + 1).clamp(1, _questionCount);
    final progress = switch (_step) {
      0 => 0.30,
      1 => 0.62,
      2 => 0.90,
      _ => 1.0,
    };
    final reduced = MediaQuery.disableAnimationsOf(context);
    final isReady = _step >= _questionCount;

    return LayoutBuilder(
      builder: (context, bounds) => Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(switch (_step) {
                  0 => -0.46,
                  1 => 0.46,
                  2 => -0.18,
                  _ => 0.0,
                }, -0.82),
                radius: 0.92,
                colors: [
                  _dark
                      ? palette.brandSoft.withValues(alpha: 0.85)
                      : palette.brandSoft.withValues(alpha: 0.92),
                  palette.background,
                ],
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  children: [
                    Visibility(
                      visible: _step > 0,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: _HeaderIconButton(
                        tooltip: l10n.onboardingBack,
                        icon: Icons.chevron_left_rounded,
                        onPressed: _saving ? null : () => _goTo(_step - 1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Semantics(
                        label: l10n.onboardingStep(current, _questionCount),
                        child: _AnimatedProgressBar(
                          progress: progress,
                          complete: isReady,
                          reduced: reduced,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ExcludeSemantics(
                      child: AnimatedSwitcher(
                        duration: reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        child: isReady
                            ? Icon(
                                Icons.check_circle_rounded,
                                key: const ValueKey('done'),
                                size: 20,
                                color: palette.success,
                              )
                            : Text(
                                '$current/$_questionCount',
                                key: ValueKey(current),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _HeaderIconButton(
                      tooltip: _dark
                          ? l10n.onboardingLight
                          : l10n.onboardingDark,
                      icon: _dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      onPressed: _saving
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              setState(() => _dark = !_dark);
                            },
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  children: [
                    OnboardingScene(
                      step: _step,
                      reaction: _reaction,
                      message: _eloMessage(l10n),
                      compact: bounds.maxHeight < 680,
                    ),
                    AnimatedSwitcher(
                      duration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 280),
                      reverseDuration: reduced
                          ? Duration.zero
                          : const Duration(milliseconds: 130),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeIn,
                      layoutBuilder: (currentChild, previousChildren) => Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          for (final child in previousChildren)
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: IgnorePointer(
                                child: ExcludeSemantics(child: child),
                              ),
                            ),
                          ?currentChild,
                        ],
                      ),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(
                            begin: Offset(
                              reduced ? 0 : 0.06 * _direction,
                              0,
                            ),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: _panel(context, l10n, reduced),
                    ),
                  ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.background,
                  border: Border(
                    top: BorderSide(
                      color: palette.border.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                  child: Column(
                    children: [
                      if (_saveFailed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              l10n.onboardingSaveError,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: palette.error,
                              ),
                            ),
                          ),
                        ),
                      ElokentPrimaryButton(
                        expand: true,
                        isLoading: _saving,
                        label: switch (_step) {
                          2 => l10n.onboardingReview,
                          3 => l10n.onboardingStart,
                          _ => l10n.onboardingContinue,
                        },
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: _saving
                            ? null
                            : () {
                                if (_step < _questionCount) {
                                  _goTo(_step + 1);
                                } else {
                                  _save();
                                }
                              },
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: palette.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              l10n.onboardingGuestNote,
                              style: theme.textTheme.labelSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _panel(
    BuildContext context,
    AppLocalizations l10n,
    bool reduced,
  ) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final goals = [
      (
        PracticeGoal.general,
        Icons.forum_rounded,
        l10n.onboardingGoalGeneral,
        l10n.onboardingGoalGeneralHint,
      ),
      (
        PracticeGoal.confidence,
        Icons.verified_user_rounded,
        l10n.onboardingGoalConfidence,
        l10n.onboardingGoalConfidenceHint,
      ),
      (
        PracticeGoal.diction,
        Icons.graphic_eq_rounded,
        l10n.onboardingGoalDiction,
        l10n.onboardingGoalDictionHint,
      ),
      (
        PracticeGoal.speech,
        Icons.mic_rounded,
        l10n.onboardingGoalSpeech,
        l10n.onboardingGoalSpeechHint,
      ),
    ];

    final title = switch (_step) {
      0 => l10n.onboardingGoalQuestion,
      1 => l10n.onboardingLevelQuestion,
      2 => l10n.onboardingPaceQuestion,
      _ => l10n.onboardingReady,
    };
    final description = switch (_step) {
      0 => l10n.onboardingGoalHint,
      1 => l10n.onboardingLevelHint,
      2 => l10n.onboardingPaceHint,
      _ => l10n.onboardingReadyHint,
    };

    final selectedGoal = goals.firstWhere((item) => item.$1 == _goal);

    final options = switch (_step) {
      0 => [
        for (final (goal, icon, label, hint) in goals)
          _TactileOptionCard(
            leading: Icon(icon, size: 20),
            title: label,
            subtitle: hint,
            selected: _goal == goal,
            reduced: reduced,
            onTap: () => _select(() => _goal = goal),
          ),
      ],
      1 => [
        _TactileOptionCard(
          leading: const _LevelBarsIcon(activeBars: 1),
          title: l10n.onboardingBeginner,
          subtitle: l10n.onboardingBeginnerHint,
          selected: _level == Level.beginner,
          reduced: reduced,
          onTap: () => _select(() => _level = Level.beginner),
        ),
        _TactileOptionCard(
          leading: const _LevelBarsIcon(activeBars: 2),
          title: l10n.onboardingIntermediate,
          subtitle: l10n.onboardingIntermediateHint,
          selected: _level == Level.intermediate,
          reduced: reduced,
          onTap: () => _select(() => _level = Level.intermediate),
        ),
      ],
      2 => [
        for (final (minutes, tag, subtitle, recommended) in [
          (5, l10n.onboardingPaceExpress, l10n.onboardingFiveMinutes, true),
          (10, l10n.onboardingPaceRegular, l10n.onboardingTenMinutes, false),
          (15, l10n.onboardingPaceIntensive, l10n.onboardingFifteenMinutes, false),
        ])
          _TactileOptionCard(
            leading: const Icon(Icons.schedule_rounded, size: 20),
            title: l10n.onboardingMinutes(minutes),
            subtitle: subtitle,
            badge: recommended ? l10n.onboardingRecommended : null,
            meta: '$tag · ${l10n.onboardingWeeklyMinutes(minutes * 7)}',
            selected: _minutes == minutes,
            reduced: reduced,
            onTap: () => _select(() => _minutes = minutes),
          ),
      ],
      _ => <Widget>[],
    };

    return Column(
      key: ValueKey(_step),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            title,
            textAlign: _step == _questionCount
                ? TextAlign.center
                : TextAlign.start,
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          textAlign: _step == _questionCount
              ? TextAlign.center
              : TextAlign.start,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: 11),
        for (var i = 0; i < options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _StaggeredEntrance(
              index: i,
              direction: _direction,
              reduced: reduced,
              child: options[i],
            ),
          ),
        if (_step == _questionCount) ...[
          _StaggeredEntrance(
            index: 0,
            direction: _direction,
            reduced: reduced,
            child: ElokentSurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _PlanSummaryRow(
                    icon: Icon(selectedGoal.$2, size: 19),
                    label: l10n.onboardingGoal,
                    value: selectedGoal.$3,
                    editTooltip: l10n.onboardingEditChoice,
                    onTap: () => _goTo(0),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: palette.border.withValues(alpha: 0.7),
                  ),
                  _PlanSummaryRow(
                    icon: _LevelBarsIcon(
                      activeBars: _level == Level.beginner ? 1 : 2,
                    ),
                    label: l10n.onboardingLevel,
                    value: _level == Level.beginner
                        ? l10n.onboardingBeginner
                        : l10n.onboardingIntermediate,
                    editTooltip: l10n.onboardingEditChoice,
                    onTap: () => _goTo(1),
                  ),
                  Divider(
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                    color: palette.border.withValues(alpha: 0.7),
                  ),
                  _PlanSummaryRow(
                    icon: const Icon(Icons.schedule_rounded, size: 19),
                    label: l10n.onboardingPerDay,
                    value: l10n.onboardingMinutes(_minutes),
                    trailingMeta: l10n.onboardingWeeklyMinutes(_minutes * 7),
                    editTooltip: l10n.onboardingEditChoice,
                    onTap: () => _goTo(2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _StaggeredEntrance(
            index: 1,
            direction: _direction,
            reduced: reduced,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.brandSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: palette.brand.withValues(alpha: 0.28),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: palette.brandStrong,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.onboardingFirstSessionTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: _dark ? palette.brand : palette.brandStrong,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _firstSessionPreview(l10n),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: palette.surface,
        foregroundColor: palette.text,
        minimumSize: const Size(44, 44),
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: Icon(icon, size: 20),
    );
  }
}

class _AnimatedProgressBar extends StatelessWidget {
  const _AnimatedProgressBar({
    required this.progress,
    required this.complete,
    required this.reduced,
  });

  final double progress;
  final bool complete;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final fillColor = complete ? palette.success : palette.brand;

    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: palette.border.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
      ),
      clipBehavior: Clip.antiAlias,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: progress),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 360),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: value.clamp(0.0, 1.0),
          child: AnimatedContainer(
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 240),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                height: 2.5,
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.30),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StaggeredEntrance extends StatelessWidget {
  const _StaggeredEntrance({
    required this.index,
    required this.direction,
    required this.reduced,
    required this.child,
  });

  final int index;
  final int direction;
  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduced) return child;
    final delayMs = index * 45;
    final totalMs = 260 + delayMs;
    final delayFraction = delayMs / totalMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      builder: (context, raw, builtChild) {
        final t = Curves.easeOutCubic.transform(
          ((raw - delayFraction) / (1.0 - delayFraction)).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(12.0 * direction * (1.0 - t), 6.0 * (1.0 - t)),
            child: builtChild,
          ),
        );
      },
      child: child,
    );
  }
}

class _TactileOptionCard extends StatefulWidget {
  const _TactileOptionCard({
    required this.leading,
    required this.title,
    this.subtitle,
    this.badge,
    this.meta,
    required this.selected,
    required this.reduced,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final String? badge;
  final String? meta;
  final bool selected;
  final bool reduced;
  final VoidCallback onTap;

  @override
  State<_TactileOptionCard> createState() => _TactileOptionCardState();
}

class _TactileOptionCardState extends State<_TactileOptionCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selected = widget.selected;
    final duration = widget.reduced
        ? Duration.zero
        : const Duration(milliseconds: 180);

    final backgroundColor = selected
        ? (isDark ? palette.brandSoft : const Color(0xFFEDF7FF))
        : palette.surface;
    final iconBgColor = selected ? palette.brand : palette.brandSoft;
    final iconFgColor = selected
        ? (isDark ? palette.background : Colors.white)
        : (isDark ? palette.brand : palette.brandStrong);

    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTapDown: (_) => _setPressed(true),
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: (_pressed && !widget.reduced) ? 0.975 : 1.0,
          duration: widget.reduced
              ? Duration.zero
              : const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected
                    ? palette.brand
                    : palette.border.withValues(alpha: isDark ? 0.8 : 0.95),
                width: selected ? 2.0 : 1.2,
              ),
              boxShadow: [
                if (selected)
                  BoxShadow(
                    color: palette.brand.withValues(alpha: isDark ? 0.18 : 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  )
                else
                  BoxShadow(
                    color: (isDark ? Colors.black : const Color(0xFF172B40))
                        .withValues(alpha: isDark ? 0.18 : 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: duration,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconTheme(
                    data: IconThemeData(color: iconFgColor, size: 20),
                    child: Center(child: widget.leading),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Text(
                            widget.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                            ),
                          ),
                          if (widget.badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: palette.accent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                widget.badge!,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: ElokentColors.lightText,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          if (widget.meta != null)
                            Text(
                              widget.meta!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: selected
                                    ? (isDark
                                          ? palette.brand
                                          : palette.brandStrong)
                                    : palette.textSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 1),
                        Text(
                          widget.subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _AnimatedCheckCircle(
                  selected: selected,
                  reduced: widget.reduced,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedCheckCircle extends StatelessWidget {
  const _AnimatedCheckCircle({
    required this.selected,
    required this.reduced,
  });

  final bool selected;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? palette.brand : Colors.transparent,
        border: Border.all(
          color: selected ? palette.brand : palette.border,
          width: 1.8,
        ),
      ),
      child: Center(
        child: AnimatedScale(
          scale: selected ? 1.0 : 0.0,
          duration: reduced ? Duration.zero : const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          child: Icon(
            Icons.check_rounded,
            size: 14,
            color: isDark ? palette.background : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _LevelBarsIcon extends StatelessWidget {
  const _LevelBarsIcon({required this.activeBars});

  final int activeBars;

  @override
  Widget build(BuildContext context) {
    final fg = IconTheme.of(context).color ?? context.elokentColors.brandStrong;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            width: 4,
            height: 7.0 + i * 4.5,
            margin: EdgeInsets.only(left: i == 0 ? 0 : 2.5),
            decoration: BoxDecoration(
              color: i < activeBars ? fg : fg.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    );
  }
}

class _PlanSummaryRow extends StatelessWidget {
  const _PlanSummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailingMeta,
    required this.editTooltip,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final String value;
  final String? trailingMeta;
  final String editTooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: '$editTooltip $label : $value',
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.brandSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: IconTheme(
                  data: IconThemeData(
                    color: isDark ? palette.brand : palette.brandStrong,
                    size: 19,
                  ),
                  child: Center(child: icon),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.labelSmall),
                    const SizedBox(height: 1),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(
                          value,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                          ),
                        ),
                        if (trailingMeta != null)
                          Text(
                            trailingMeta!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: isDark
                                  ? palette.brand
                                  : palette.brandStrong,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit_outlined,
                size: 17,
                color: palette.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
