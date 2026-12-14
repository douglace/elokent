import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../pedagogy/data/pedagogy_providers.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../../speeches/presentation/speech_labels.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../../teleprompter/data/speech_recorder.dart';

enum _ImproPhase { ready, prep, speaking, debrief }

/// Exercice d'improvisation structurée : préparation courte + prise de parole
/// chronométrée guidée en 3 temps (Accroche → Développement → Chute).
class ImprovisationScreen extends ConsumerStatefulWidget {
  const ImprovisationScreen({super.key, this.recorderFactory});

  final SpeechRecorder Function()? recorderFactory;

  @override
  ConsumerState<ImprovisationScreen> createState() =>
      _ImprovisationScreenState();
}

class _ImprovisationScreenState extends ConsumerState<ImprovisationScreen> {
  int _selectedIndex = 0;
  _ImproPhase _phase = _ImproPhase.ready;
  int _secondsRemaining = 0;
  int _spokenSeconds = 0;
  Timer? _timer;
  bool _recordWithMic = false;
  SpeechRecorder? _recorder;
  SpeechAudioPlayer? _player;
  Uint8List? _recordedWav;
  bool _playing = false;
  final Set<String> _checked = <String>{};

  static const _selfChecks = [
    'Accroche claire dès les 5 premières secondes',
    'Idées reliées par un fil simple',
    'Silence posé avant ou après la chute',
  ];

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_cleanupAudio());
    super.dispose();
  }

  Future<void> _cleanupAudio() async {
    final rec = _recorder;
    _recorder = null;
    if (rec != null) {
      try {
        await rec.dispose();
      } catch (_) {}
    }
    final player = _player;
    _player = null;
    if (player != null) {
      try {
        await player.dispose();
      } catch (_) {}
    }
  }

  void _startPrep(PracticeExercise exercise) {
    _timer?.cancel();
    unawaited(_cleanupAudio());
    setState(() {
      _phase = _ImproPhase.prep;
      _secondsRemaining = exercise.prepSeconds;
      _spokenSeconds = 0;
      _recordedWav = null;
      _checked.clear();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        unawaited(_startSpeaking(exercise));
      }
    });
  }

  Future<void> _startSpeaking(PracticeExercise exercise) async {
    _timer?.cancel();
    if (_recordWithMic) {
      final rec = (widget.recorderFactory ?? MicSpeechRecorder.new)();
      try {
        final allowed = await rec.requestPermission();
        if (allowed && mounted) {
          _recorder = rec;
          await rec.start(onInterrupted: () {});
        } else {
          await rec.dispose();
        }
      } catch (_) {
        await rec.dispose();
      }
    }
    if (!mounted) return;
    setState(() {
      _phase = _ImproPhase.speaking;
      _secondsRemaining = exercise.speakSeconds;
      _spokenSeconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _spokenSeconds++;
      if (_secondsRemaining > 1) {
        setState(() => _secondsRemaining--);
      } else {
        unawaited(_finishSpeaking(exercise));
      }
    });
  }

  Future<void> _finishSpeaking(PracticeExercise exercise) async {
    _timer?.cancel();
    _timer = null;
    Uint8List? wav;
    final rec = _recorder;
    _recorder = null;
    if (rec != null) {
      try {
        wav = await rec.stopAndEncodeWav();
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _recordedWav = wav;
      _phase = _ImproPhase.debrief;
    });
    await _saveSession(exercise);
  }

  Future<void> _saveSession(PracticeExercise exercise) async {
    final now = DateTime.now();
    final duration = _spokenSeconds > 0 ? _spokenSeconds : 15;
    await ref
        .read(localStoreProvider)
        .saveSession(
          PracticeSession(
            id: 'impro-${exercise.slug}-${now.millisecondsSinceEpoch}',
            kind: SessionKind.exercise,
            sourceId: 'impro:${exercise.slug}',
            status: SessionStatus.completed,
            startedAt: now.subtract(Duration(seconds: duration)),
            completedAt: now,
            localDate: now.toIso8601String().substring(0, 10),
            activeSeconds: duration,
            skills: const [Skill.improvisation, Skill.rhetoric],
          ),
        );
    ref.invalidate(sessionsProvider);
  }

  Future<void> _toggleReplay() async {
    final wav = _recordedWav;
    if (wav == null || wav.isEmpty) return;
    if (_playing) {
      await _player?.pause();
      if (mounted) setState(() => _playing = false);
      return;
    }
    await _player?.dispose();
    final player = SpeechAudioPlayer();
    _player = player;
    try {
      await player.load(wav);
      if (!mounted) return;
      setState(() => _playing = true);
      await player.play();
    } catch (_) {
      if (mounted) setState(() => _playing = false);
    }
  }

  String _formatClock(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final all = ref.watch(exercisesProvider).valueOrNull ?? const [];
    final exercises = all.where((e) => e.isImprovisation).toList();

    if (exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Improvisation')),
        body: ref.watch(exercisesProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.bolt_rounded,
                title: 'Aucun sujet d’improvisation disponible',
              ),
      );
    }

    final idx = _selectedIndex.clamp(0, exercises.length - 1);
    final exercise = exercises[idx];
    final active =
        _phase == _ImproPhase.prep || _phase == _ImproPhase.speaking;

    final progress = exercise.speakSeconds == 0
        ? 0.0
        : (_spokenSeconds / exercise.speakSeconds).clamp(0.0, 1.0);
    final stageHint = progress < 0.22
        ? 'Temps 1 · Pose ton accroche'
        : progress < 0.78
        ? 'Temps 2 · Développe avec un exemple concret'
        : 'Temps 3 · Prépare ta chute et un silence final';

    return Scaffold(
      appBar: AppBar(title: const Text('Improvisation guidée')),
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
                        onSelected: active
                            ? null
                            : (_) {
                                _timer?.cancel();
                                setState(() {
                                  _selectedIndex = i;
                                  _phase = _ImproPhase.ready;
                                });
                              },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                ElokentSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          TagChip(label: levelLabel(l10n, exercise.difficulty)),
                          TagChip(label: '${exercise.speakSeconds} s'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        exercise.promptContent,
                        style: theme.textTheme.titleLarge?.copyWith(height: 1.35),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: palette.brandSoft.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.route_rounded,
                              size: 18,
                              color: palette.brand,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                exercise.structureHint,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: palette.text,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (_phase == _ImproPhase.ready) ...[
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enregistrer ma prise pour me réécouter'),
                    subtitle: Text(
                      '100 % local sur ton appareil',
                      style: theme.textTheme.bodySmall,
                    ),
                    value: _recordWithMic,
                    onChanged: (v) => setState(() => _recordWithMic = v),
                  ),
                  const SizedBox(height: 10),
                  ElokentPrimaryButton(
                    expand: true,
                    icon: Icons.play_arrow_rounded,
                    label: 'Lancer (${exercise.prepSeconds} s de préparation)',
                    onPressed: () => _startPrep(exercise),
                  ),
                ] else if (_phase == _ImproPhase.prep) ...[
                  ElokentSurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          'PRÉPARATION',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: palette.brand,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_secondsRemaining s',
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: palette.brand,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Choisis ton accroche et ton idée principale. Pas besoin de tout écrire.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElokentPrimaryButton(
                    expand: true,
                    icon: Icons.mic_rounded,
                    label: 'Parler maintenant',
                    onPressed: () => _startSpeaking(exercise),
                  ),
                ] else if (_phase == _ImproPhase.speaking) ...[
                  ElokentSurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          _formatClock(_secondsRemaining),
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: palette.brand,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            color: palette.brand,
                            backgroundColor: palette.border,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            stageHint,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: palette.brand,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElokentPrimaryButton(
                    expand: true,
                    icon: Icons.stop_rounded,
                    label: 'Terminer mon improvisation',
                    onPressed: () => _finishSpeaking(exercise),
                  ),
                ] else ...[
                  ElokentSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: palette.success,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Bravo, tu as tenu $_spokenSeconds s !',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        if (_recordedWav != null) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _toggleReplay,
                            icon: Icon(
                              _playing
                                  ? Icons.pause_rounded
                                  : Icons.headphones_rounded,
                            ),
                            label: Text(
                              _playing ? 'Mettre en pause' : 'Réécouter ma prise',
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Text(
                          'Auto-observation rapide',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final item in _selfChecks)
                              FilterChip(
                                label: Text(item),
                                selected: _checked.contains(item),
                                onSelected: (v) {
                                  setState(() {
                                    if (v) {
                                      _checked.add(item);
                                    } else {
                                      _checked.remove(item);
                                    }
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElokentPrimaryButton(
                    expand: true,
                    icon: Icons.replay_rounded,
                    label: 'Recommencer',
                    onPressed: () => _startPrep(exercise),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
