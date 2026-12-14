import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../data/speech_recorder.dart';
import '../domain/eloquence_markup_parser.dart';
import '../domain/local_voice_analyzer.dart';

/// Volet de fin de lecture : bilan calme, réécoute audio facultative (avec
/// comparaison 1re prise si disponible), repères acoustiques 100 % locaux,
/// auto-observation ciblée et proposition d'étape suivante.
class TeleprompterDebriefSheet extends StatefulWidget {
  const TeleprompterDebriefSheet({
    super.key,
    required this.elapsedSeconds,
    required this.averageWpm,
    required this.aidLevel,
    this.focusSkills = const [],
    this.recordedWav,
    this.firstTakeWav,
    this.voiceObservation,
    this.savedLocally = false,
    this.onDeleteRecording,
    this.onRatingSelected,
    required this.onReplay,
    required this.onDone,
  });

  final int elapsedSeconds;
  final int averageWpm;
  final PromptAidLevel aidLevel;
  final List<String> focusSkills;
  final Uint8List? recordedWav;
  final Uint8List? firstTakeWav;
  final LocalVoiceObservation? voiceObservation;
  final bool savedLocally;
  final Future<void> Function()? onDeleteRecording;
  final ValueChanged<int>? onRatingSelected;
  final ValueChanged<PromptAidLevel?> onReplay;
  final VoidCallback onDone;

  @override
  State<TeleprompterDebriefSheet> createState() =>
      _TeleprompterDebriefSheetState();
}

class _TeleprompterDebriefSheetState extends State<TeleprompterDebriefSheet> {
  SpeechAudioPlayer? _player;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _playing = false;
  bool _audioReady = false;
  bool _deleted = false;
  bool _playingFirstTake = false;
  int? _rating;
  final Set<String> _checkedItems = <String>{};

  @override
  void initState() {
    super.initState();
    final wav = widget.recordedWav;
    if (wav != null && wav.isNotEmpty) {
      unawaited(_initPlayer(wav));
    }
  }

  Future<void> _initPlayer(Uint8List wav) async {
    await _disposePlayer();
    final player = SpeechAudioPlayer();
    _player = player;
    _posSub = player.onPositionChanged.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });
    _durSub = player.onDurationChanged.listen((dur) {
      if (mounted) setState(() => _duration = dur);
    });
    _stateSub = player.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _playing = state == PlayerState.playing;
        if (state == PlayerState.completed) _position = Duration.zero;
      });
    });
    try {
      await player.load(wav);
      if (mounted) {
        setState(() {
          _audioReady = true;
          _position = Duration.zero;
        });
      }
    } catch (_) {
      // Si la lecture audio n'est pas disponible (ex: environnement de test),
      // on n'empêche pas le débrief de fonctionner.
    }
  }

  Future<void> _switchAudioSource({required bool firstTake}) async {
    final target = firstTake ? widget.firstTakeWav : widget.recordedWav;
    if (target == null || target.isEmpty) return;
    setState(() {
      _playingFirstTake = firstTake;
      _audioReady = false;
      _playing = false;
      _position = Duration.zero;
      _duration = Duration.zero;
    });
    await _initPlayer(target);
  }

  @override
  void dispose() {
    unawaited(_disposePlayer());
    super.dispose();
  }

  Future<void> _disposePlayer() async {
    await _posSub?.cancel();
    await _durSub?.cancel();
    await _stateSub?.cancel();
    await _player?.dispose();
    _player = null;
  }

  Future<void> _toggleAudio() async {
    final player = _player;
    if (player == null || !_audioReady) return;
    if (_playing) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  Future<void> _deleteAudio() async {
    await _disposePlayer();
    await widget.onDeleteRecording?.call();
    if (mounted) {
      setState(() {
        _deleted = true;
        _audioReady = false;
        _playing = false;
      });
    }
  }

  String _formatDuration(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes == 0) return '$seconds s';
    return '$minutes min ${seconds.toString().padLeft(2, '0')} s';
  }

  String _formatClock(Duration value) {
    final minutes = value.inMinutes;
    final seconds = value.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final hasAudio = widget.recordedWav != null && !_deleted;
    final hasFirstTake =
        hasAudio &&
        widget.firstTakeWav != null &&
        widget.firstTakeWav!.isNotEmpty;
    final checks = debriefChecksForSkills(widget.focusSkills);
    final obs = !_deleted ? widget.voiceObservation : null;

    final nextAid = switch (widget.aidLevel) {
      PromptAidLevel.guided => (
        PromptAidLevel.minimal,
        l10n.teleprompterDebriefSuggestionMinimal,
      ),
      PromptAidLevel.minimal => (
        PromptAidLevel.stage,
        l10n.teleprompterDebriefSuggestionStage,
      ),
      PromptAidLevel.stage => (
        PromptAidLevel.keywords,
        'Prêt à mémoriser en mode Mots-clés ?',
      ),
      PromptAidLevel.keywords => null,
    };

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const Center(
                child: EloMascot(
                  size: 72,
                  expression: EloExpression.celebrating,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.teleprompterDebriefTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.teleprompterDebriefSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 20),

              // Statistiques sobres
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: l10n.teleprompterDebriefDuration,
                      value: _formatDuration(widget.elapsedSeconds),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      label: l10n.teleprompterDebriefPace,
                      value: l10n.teleprompterWpmLabel(widget.averageWpm),
                    ),
                  ),
                ],
              ),

              // Repères acoustiques locaux (factuels, sans note ni jugement)
              if (obs != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.background,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: palette.brand.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.graphic_eq_rounded,
                            size: 16,
                            color: palette.brand,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Repères de ta prise (100 % local)',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: palette.brand,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _ObservationRow(
                        label: 'Pauses nettes détectées',
                        value: obs.expectedCues > 0
                            ? '${obs.pauseCount} (texte : ${obs.expectedCues} repères)'
                            : '${obs.pauseCount}',
                      ),
                      const SizedBox(height: 4),
                      _ObservationRow(
                        label: 'Relief vocal',
                        value: obs.reliefLabel,
                      ),
                      const SizedBox(height: 4),
                      _ObservationRow(
                        label: 'Temps de parole / silence',
                        value:
                            '${(obs.speechRatio * 100).round()} % parole · ${((1 - obs.speechRatio) * 100).round()} % respiration',
                      ),
                    ],
                  ),
                ),
              ],

              // Réécoute audio facultative (+ comparaison Avant / Après)
              if (hasAudio) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.background,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (hasFirstTake) ...[
                        Row(
                          children: [
                            Expanded(
                              child: ChoiceChip(
                                label: const Text('Cette prise'),
                                selected: !_playingFirstTake,
                                onSelected: (_) =>
                                    _switchAudioSource(firstTake: false),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ChoiceChip(
                                label: const Text('Ma 1re prise'),
                                selected: _playingFirstTake,
                                onSelected: (_) =>
                                    _switchAudioSource(firstTake: true),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          IconButton.filled(
                            style: IconButton.styleFrom(
                              backgroundColor: palette.brandStrong,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _audioReady ? _toggleAudio : null,
                            icon: Icon(
                              _playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            tooltip: _playing
                                ? l10n.teleprompterDebriefReplayPause
                                : l10n.teleprompterDebriefReplay,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _playingFirstTake
                                      ? 'Réécouter ma 1re prise'
                                      : l10n.teleprompterDebriefReplay,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text(
                                  '${_formatClock(_position)} / ${_formatClock(_duration)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!_playingFirstTake)
                            IconButton(
                              tooltip: l10n.teleprompterDebriefDeleteTake,
                              onPressed: _deleteAudio,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: palette.error,
                              ),
                            ),
                        ],
                      ),
                      if (_duration.inMilliseconds > 0)
                        Slider(
                          value: _position.inMilliseconds
                              .clamp(0, _duration.inMilliseconds)
                              .toDouble(),
                          max: _duration.inMilliseconds.toDouble(),
                          onChanged: (ms) =>
                              _player?.seek(Duration(milliseconds: ms.round())),
                        ),
                      if (widget.savedLocally)
                        Text(
                          l10n.teleprompterDebriefSaved,
                          style: theme.textTheme.labelSmall,
                        ),
                    ],
                  ),
                ),
              ] else if (_deleted) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.teleprompterDebriefDeleted,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],

              // Auto-évaluation bienveillante (accessible immédiatement sans scroller)
              const SizedBox(height: 16),
              Text(
                l10n.teleprompterDebriefFeeling,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final (value, label) in [
                    (1, l10n.teleprompterDebriefRatingLow),
                    (2, l10n.teleprompterDebriefRatingMid),
                    (3, l10n.teleprompterDebriefRatingHigh),
                  ])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: value == 3 ? 0 : 8),
                        child: Material(
                          color: _rating == value
                              ? palette.brandSoft
                              : palette.background,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setState(() => _rating = value);
                              widget.onRatingSelected?.call(value);
                            },
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 44),
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _rating == value
                                      ? palette.brand
                                      : palette.border,
                                  width: _rating == value ? 1.5 : 1,
                                ),
                              ),
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: _rating == value
                                      ? palette.brand
                                      : palette.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

              // Auto-observation ciblée sur les techniques du discours
              if (checks.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Points travaillés sur ce discours',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in checks)
                      FilterChip(
                        label: Text(item),
                        selected: _checkedItems.contains(item),
                        selectedColor: palette.brandSoft,
                        checkmarkColor: palette.brand,
                        labelStyle: theme.textTheme.labelMedium?.copyWith(
                          color: _checkedItems.contains(item)
                              ? palette.brand
                              : palette.text,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _checkedItems.add(item);
                            } else {
                              _checkedItems.remove(item);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ],

              // Suggestion douce d'autonomie
              if (nextAid != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.brand,
                    side: BorderSide(
                      color: palette.brand.withValues(alpha: 0.6),
                    ),
                  ),
                  onPressed: () {
                    unawaited(_disposePlayer());
                    widget.onReplay(nextAid.$1);
                  },
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text(nextAid.$2),
                ),
              ],

              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.text,
                        side: BorderSide(color: palette.border),
                      ),
                      onPressed: () {
                        unawaited(_disposePlayer());
                        widget.onReplay(null);
                      },
                      icon: const Icon(Icons.replay_rounded),
                      label: Text(l10n.teleprompterDebriefReplaySpeech),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElokentPrimaryButton(
                      expand: true,
                      onPressed: () {
                        unawaited(_disposePlayer());
                        widget.onDone();
                      },
                      label: l10n.teleprompterDebriefDone,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ObservationRow extends StatelessWidget {
  const _ObservationRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.labelMedium?.copyWith(
              color: palette.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.brandSoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: palette.brand,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
