import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../pedagogy/data/pedagogy_providers.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../../speeches/presentation/speech_widgets.dart';

enum _BreathPhase { idle, inhale, hold, exhale, done }

/// Exercice de respiration guidée (4-4-6 anti-trac, 4-2-8 soutien vocal).
class BreathingScreen extends ConsumerStatefulWidget {
  const BreathingScreen({super.key});

  @override
  ConsumerState<BreathingScreen> createState() => _BreathingScreenState();
}

class _BreathingScreenState extends ConsumerState<BreathingScreen> {
  int _selectedIndex = 0;
  _BreathPhase _phase = _BreathPhase.idle;
  int _cycle = 1;
  int _secondsLeft = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    setState(() {
      _phase = _BreathPhase.idle;
      _cycle = 1;
      _secondsLeft = 0;
    });
  }

  void _start(PracticeExercise exercise) {
    _timer?.cancel();
    setState(() {
      _cycle = 1;
      _elapsedSeconds = 0;
      _phase = _BreathPhase.inhale;
      _secondsLeft = exercise.inhaleSeconds;
    });
    HapticFeedback.selectionClick().ignore();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _tick(exercise);
    });
  }

  void _tick(PracticeExercise exercise) {
    _elapsedSeconds++;
    if (_secondsLeft > 1) {
      setState(() => _secondsLeft--);
      return;
    }

    switch (_phase) {
      case _BreathPhase.inhale:
        if (exercise.holdSeconds > 0) {
          setState(() {
            _phase = _BreathPhase.hold;
            _secondsLeft = exercise.holdSeconds;
          });
        } else {
          setState(() {
            _phase = _BreathPhase.exhale;
            _secondsLeft = exercise.exhaleSeconds;
          });
        }
        HapticFeedback.selectionClick().ignore();
      case _BreathPhase.hold:
        setState(() {
          _phase = _BreathPhase.exhale;
          _secondsLeft = exercise.exhaleSeconds;
        });
        HapticFeedback.selectionClick().ignore();
      case _BreathPhase.exhale:
        if (_cycle < exercise.cycles) {
          setState(() {
            _cycle++;
            _phase = _BreathPhase.inhale;
            _secondsLeft = exercise.inhaleSeconds;
          });
          HapticFeedback.selectionClick().ignore();
        } else {
          _timer?.cancel();
          _timer = null;
          setState(() {
            _phase = _BreathPhase.done;
            _secondsLeft = 0;
          });
          unawaited(_recordSession(exercise));
        }
      case _BreathPhase.idle:
      case _BreathPhase.done:
        break;
    }
  }

  Future<void> _recordSession(PracticeExercise exercise) async {
    final now = DateTime.now();
    await ref
        .read(localStoreProvider)
        .saveSession(
          PracticeSession(
            id: 'breathing-${exercise.slug}-${now.millisecondsSinceEpoch}',
            kind: SessionKind.exercise,
            sourceId: 'breathing:${exercise.slug}',
            status: SessionStatus.completed,
            startedAt: now.subtract(Duration(seconds: _elapsedSeconds)),
            completedAt: now,
            localDate: now.toIso8601String().substring(0, 10),
            activeSeconds: _elapsedSeconds > 0 ? _elapsedSeconds : 30,
            skills: const [Skill.voice, Skill.presence],
          ),
        );
    ref.invalidate(sessionsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final all = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final exercises = all.where((e) => e.isBreathing).toList();

    if (exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Souffle & calme')),
        body: ref.watch(exercisesProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.air_rounded,
                title: 'Aucun exercice de souffle disponible',
              ),
      );
    }

    final idx = _selectedIndex.clamp(0, exercises.length - 1);
    final exercise = exercises[idx];
    final running =
        _phase == _BreathPhase.inhale ||
        _phase == _BreathPhase.hold ||
        _phase == _BreathPhase.exhale;

    final phaseLabel = switch (_phase) {
      _BreathPhase.idle => 'Prêt à poser ta voix ?',
      _BreathPhase.inhale => 'Inspire doucement par le nez',
      _BreathPhase.hold => 'Stabilise sans tension',
      _BreathPhase.exhale => 'Expire lentement et régulièrement',
      _BreathPhase.done => 'Souffle posé — ta voix est prête !',
    };

    final circleScale = switch (_phase) {
      _BreathPhase.inhale => 1.0,
      _BreathPhase.hold => 1.0,
      _BreathPhase.exhale => 0.62,
      _BreathPhase.idle || _BreathPhase.done => 0.74,
    };

    final phaseDuration = switch (_phase) {
      _BreathPhase.inhale => Duration(seconds: exercise.inhaleSeconds),
      _BreathPhase.hold => const Duration(milliseconds: 300),
      _BreathPhase.exhale => Duration(seconds: exercise.exhaleSeconds),
      _BreathPhase.idle || _BreathPhase.done => const Duration(milliseconds: 350),
    };

    final circleColor = switch (_phase) {
      _BreathPhase.inhale => palette.brand,
      _BreathPhase.hold => palette.accent,
      _BreathPhase.exhale => palette.success,
      _BreathPhase.done => palette.success,
      _BreathPhase.idle => palette.brand,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Souffle & calme')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < exercises.length; i++)
                      ChoiceChip(
                        label: Text(exercises[i].title),
                        selected: i == idx,
                        onSelected: running
                            ? null
                            : (_) => setState(() {
                                _selectedIndex = i;
                                _phase = _BreathPhase.idle;
                              }),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  exercise.promptContent,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                ElokentSurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: 170,
                        height: 170,
                        child: Center(
                          child: AnimatedContainer(
                            duration: reduced
                                ? Duration.zero
                                : phaseDuration,
                            curve: Curves.easeInOut,
                            width: 160 * circleScale,
                            height: 160 * circleScale,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: circleColor.withValues(alpha: 0.16),
                              border: Border.all(
                                color: circleColor,
                                width: 3,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              running
                                  ? '$_secondsLeft s'
                                  : _phase == _BreathPhase.done
                                  ? '✓'
                                  : '${exercise.inhaleSeconds}-${exercise.holdSeconds}-${exercise.exhaleSeconds}',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: circleColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          phaseLabel,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        running
                            ? 'Cycle $_cycle sur ${exercise.cycles}'
                            : '${exercise.cycles} cycles · ~${exercise.cycles * (exercise.inhaleSeconds + exercise.holdSeconds + exercise.exhaleSeconds)} s',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ElokentPrimaryButton(
                  expand: true,
                  icon: running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                  label: running
                      ? 'Arrêter'
                      : _phase == _BreathPhase.done
                      ? 'Recommencer'
                      : 'Démarrer le souffle',
                  onPressed: running ? _stop : () => _start(exercise),
                ),
                const SizedBox(height: 14),
                Text(
                  'Respire naturellement et arrête à tout moment si tu ressens un inconfort.',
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
