import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../speeches/presentation/speech_labels.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../../teleprompter/data/speech_recorder.dart';
import '../domain/simulations.dart';

enum _SimStage { briefing, speaking, debrief }

/// Mise en situation réelle hors ligne avec objection/relance surprise à mi-parcours.
class SimulationScreen extends ConsumerStatefulWidget {
  const SimulationScreen({super.key, this.recorderFactory});

  final SpeechRecorder Function()? recorderFactory;

  @override
  ConsumerState<SimulationScreen> createState() => _SimulationScreenState();
}

class _SimulationScreenState extends ConsumerState<SimulationScreen> {
  int _selectedIndex = 0;
  _SimStage _stage = _SimStage.briefing;
  bool _enableSurprise = true;
  bool _recordWithMic = false;
  bool _objectionShown = false;
  int _secondsLeft = 0;
  int _elapsed = 0;
  Timer? _timer;

  SpeechRecorder? _recorder;
  SpeechAudioPlayer? _player;
  Uint8List? _recordedWav;
  bool _playing = false;
  final Set<String> _checked = <String>{};

  static const _checks = [
    'Calme gardé malgré la relance',
    'Pause de 1–2 s avant de répondre',
    'Conclusion nette et posée',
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

  Future<void> _start(SimulationScenario scenario) async {
    _timer?.cancel();
    await _cleanupAudio();
    if (_recordWithMic) {
      final rec = (widget.recorderFactory ?? MicSpeechRecorder.new)();
      try {
        final ok = await rec.requestPermission();
        if (ok && mounted) {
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
      _stage = _SimStage.speaking;
      _secondsLeft = scenario.speakSeconds;
      _elapsed = 0;
      _objectionShown = false;
      _recordedWav = null;
      _checked.clear();
    });
    final triggerAt = (scenario.speakSeconds * 0.45).round();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _elapsed++;
      if (_enableSurprise && !_objectionShown && _elapsed >= triggerAt) {
        HapticFeedback.mediumImpact().ignore();
        setState(() => _objectionShown = true);
      }
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        unawaited(_finish(scenario));
      }
    });
  }

  Future<void> _finish(SimulationScenario scenario) async {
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
      _stage = _SimStage.debrief;
    });
    await _saveSession(scenario);
  }

  Future<void> _saveSession(SimulationScenario scenario) async {
    final now = DateTime.now();
    final duration = _elapsed > 0 ? _elapsed : 15;
    await ref
        .read(localStoreProvider)
        .saveSession(
          PracticeSession(
            id: 'sim-${scenario.id}-${now.millisecondsSinceEpoch}',
            kind: SessionKind.exercise,
            sourceId: 'sim:${scenario.id}',
            status: SessionStatus.completed,
            startedAt: now.subtract(Duration(seconds: duration)),
            completedAt: now,
            localDate: now.toIso8601String().substring(0, 10),
            activeSeconds: duration,
            skills: const [Skill.presence, Skill.improvisation],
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

  String _formatClock(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final scenario = curatedSimulations[_selectedIndex];
    final active = _stage == _SimStage.speaking;

    return Scaffold(
      appBar: AppBar(title: const Text('Simulations réelles')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < curatedSimulations.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(curatedSimulations[i].shortLabel),
                          selected: i == _selectedIndex,
                          onSelected: active
                              ? null
                              : (_) {
                                  _timer?.cancel();
                                  setState(() {
                                    _selectedIndex = i;
                                    _stage = _SimStage.briefing;
                                    _objectionShown = false;
                                  });
                                },
                        ),
                      ],
                    ],
                  ),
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
                          TagChip(label: levelLabel(l10n, scenario.difficulty)),
                          TagChip(label: '${scenario.speakSeconds} s'),
                          TagChip(label: scenario.audience),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(scenario.title, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        scenario.prompt,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                      ),
                      const SizedBox(height: 14),
                      for (final step in scenario.structureSteps)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            step,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_stage == _SimStage.briefing) ...[
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Objection surprise à mi-parcours'),
                    subtitle: Text(
                      'Une relance réaliste apparaît pendant ta prise de parole',
                      style: theme.textTheme.bodySmall,
                    ),
                    value: _enableSurprise,
                    onChanged: (v) => setState(() => _enableSurprise = v),
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Enregistrer ma prise (local)'),
                    subtitle: Text(
                      'Pour te réécouter au débrief',
                      style: theme.textTheme.bodySmall,
                    ),
                    value: _recordWithMic,
                    onChanged: (v) => setState(() => _recordWithMic = v),
                  ),
                  const SizedBox(height: 12),
                  ElokentPrimaryButton(
                    expand: true,
                    icon: Icons.play_arrow_rounded,
                    label: 'Démarrer la simulation',
                    onPressed: () => _start(scenario),
                  ),
                ] else if (_stage == _SimStage.speaking) ...[
                  ElokentSurfaceCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          _formatClock(_secondsLeft),
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: palette.brand,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: scenario.speakSeconds == 0
                                ? 0
                                : (_elapsed / scenario.speakSeconds)
                                      .clamp(0.0, 1.0),
                            minHeight: 7,
                            color: palette.brand,
                            backgroundColor: palette.border,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_objectionShown) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: palette.warning.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: palette.warning,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.flash_on_rounded,
                                size: 18,
                                color: palette.warning,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'RELANCE SURPRISE',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: palette.warning,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            scenario.surpriseObjection,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            scenario.calmTip,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ] else if (_enableSurprise) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => setState(() => _objectionShown = true),
                      child: const Text('Afficher la relance maintenant'),
                    ),
                  ],
                  const SizedBox(height: 14),
                  ElokentPrimaryButton(
                    expand: true,
                    icon: Icons.stop_rounded,
                    label: 'Terminer la simulation',
                    onPressed: () => _finish(scenario),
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
                                'Simulation terminée ($_elapsed s) !',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          scenario.calmTip,
                          style: theme.textTheme.bodySmall,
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
                          'Auto-observation',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final item in _checks)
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
                    label: 'Refaire cette simulation',
                    onPressed: () => _start(scenario),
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
