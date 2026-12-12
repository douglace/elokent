import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/speech_recorder.dart';
import '../domain/eloquence_markup_parser.dart';
import 'eloquence_text.dart';
import 'teleprompter_debrief_sheet.dart';
import 'teleprompter_settings_sheet.dart';

/// Scène de lecture au téléprompteur (thème sombre dédié selon la charte officielle) :
/// mode immersion sans distraction, spotlight de focus, ton actif persistant,
/// ralentissement dynamique sur les silences, décompte optionnel, mode miroir,
/// enregistrement audio facultatif et débrief de fin de séance.
class TeleprompterScreen extends StatefulWidget {
  const TeleprompterScreen({
    super.key,
    required this.title,
    required this.author,
    required this.content,
    this.initialWpm = 135,
    this.recommendedWpm,
    this.initialFontSize = 28,
    this.initialShowMarkers = true,
    this.initialAidLevel,
    this.initialUseSerif = false,
    this.initialNarrowMargins = false,
    this.initialCountdown = false,
    this.initialMirrorMode = false,
    this.initialHapticCues = true,
    this.onSettingsChanged,
    this.onFinished,
    this.onRatingSelected,
    this.onRecordingSaved,
    this.onRecordingDeleted,
    this.recorderFactory,
  });

  final String title;
  final String author;
  final String content;
  final int initialWpm;
  final int? recommendedWpm;
  final double initialFontSize;
  final bool initialShowMarkers;
  final PromptAidLevel? initialAidLevel;
  final bool initialUseSerif;
  final bool initialNarrowMargins;
  final bool initialCountdown;
  final bool initialMirrorMode;
  final bool initialHapticCues;

  /// Appelé à chaque modification d'un réglage pour le mémoriser en local.
  final ValueChanged<TeleprompterSettings>? onSettingsChanged;

  /// Appelé une fois, quand le texte a défilé jusqu'au bout, avec le temps
  /// de lecture effectif en secondes.
  final ValueChanged<int>? onFinished;

  /// Auto-évaluation facultative choisie dans le débrief (1..3).
  final ValueChanged<int>? onRatingSelected;

  /// Persiste la prise audio locale en fin de lecture.
  final Future<void> Function(Uint8List wav)? onRecordingSaved;

  /// Supprime la dernière prise audio si l'utilisateur l'efface depuis le débrief.
  final Future<void> Function()? onRecordingDeleted;

  /// Permet d'injecter un enregistreur factice en test.
  final SpeechRecorder Function()? recorderFactory;

  @override
  State<TeleprompterScreen> createState() => _TeleprompterScreenState();
}

class _TeleprompterScreenState extends State<TeleprompterScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _viewportKey = GlobalKey();
  final ValueNotifier<double> _progressNotifier = ValueNotifier<double>(0);
  final ValueNotifier<EloquenceTokenType?> _activeCueNotifier =
      ValueNotifier<EloquenceTokenType?>(null);

  late final Ticker _ticker;
  late final List<EloquenceBlock> _blocks;
  late final List<EloquenceBlockPlan> _plans;
  late final List<GlobalKey> _blockKeys;
  late final int _spokenWords;

  late TeleprompterSettings _settings;

  bool _isPlaying = false;
  bool _finished = false;
  double _activeSeconds = 0;
  Duration? _lastTick;
  String? _activeTone;

  // Moteur de respiration rythmique sur [respire], [pause], [silence]
  final Set<String> _triggeredCues = <String>{};
  EloquenceCuePoint? _activeCue;
  double _cueRemainingSeconds = 0;
  double _cueTotalSeconds = 0;

  // Décompte 3·2·1 optionnel
  int? _countdownRemaining;
  Timer? _countdownTimer;

  // Enregistrement audio facultatif (Phase 2)
  bool _recordArmed = false;
  SpeechRecorder? _recorder;
  bool _recordingActive = false;

  // Retour visuel bref pour le geste −5 s
  bool _showRewindFlash = false;
  Timer? _rewindFlashTimer;
  Offset? _doubleTapPosition;

  int get _recommendedWpm => widget.recommendedWpm ?? widget.initialWpm;

  /// Temps de parole pur (hors pauses) : directement proportionnel au MPM choisi.
  double get _pureSpokenSeconds {
    final safeWpm = _settings.wpm.clamp(60, 260);
    if (_spokenWords <= 0) return 4.0;
    return math.max(3.0, (_spokenWords / safeWpm) * 60.0);
  }

  int get _estimatedTotalSeconds => math.max(
    4,
    EloquenceMarkupParser.estimateDurationSeconds(
      widget.content,
      wpm: _settings.wpm,
    ),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _blocks = EloquenceMarkupParser.parse(widget.content);
    _plans = EloquenceMarkupParser.buildPlan(_blocks);
    _blockKeys = List<GlobalKey>.generate(_blocks.length, (_) => GlobalKey());
    _spokenWords = EloquenceMarkupParser.countSpokenWords(widget.content);

    final initialAid =
        widget.initialAidLevel ??
        (widget.initialShowMarkers
            ? PromptAidLevel.guided
            : PromptAidLevel.stage);

    _settings = TeleprompterSettings(
      wpm: widget.initialWpm.clamp(80, 200),
      fontSize: widget.initialFontSize.clamp(20, 48),
      aidLevel: initialAid,
      useSerif: widget.initialUseSerif,
      narrowMargins: widget.initialNarrowMargins,
      countdown: widget.initialCountdown,
      mirrorMode: widget.initialMirrorMode,
      hapticCues: widget.initialHapticCues,
    );

    _activeTone = _plans
        .where((plan) => plan.activeTone != null)
        .firstOrNull
        ?.activeTone;
    _ticker = createTicker(_onTick);
    _scrollController.addListener(_onScrollChanged);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _cancelCountdown();
      if (_isPlaying) _pausePlayback();
    }
  }

  void _onScrollChanged() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final maxExtent = position.maxScrollExtent;
    final progress = maxExtent <= 0
        ? 0.0
        : (position.pixels / maxExtent).clamp(0.0, 1.0);
    if ((progress - _progressNotifier.value).abs() > 0.001) {
      _progressNotifier.value = progress;
    }
    _syncActiveTone();
  }

  /// Mesure quel bloc traverse actuellement la ligne de lecture dans le tiers supérieur.
  ({EloquenceBlockPlan plan, double fraction})? _blockAtFocusLine() {
    final viewportContext = _viewportKey.currentContext;
    if (viewportContext == null) return null;
    final viewportBox = viewportContext.findRenderObject() as RenderBox?;
    if (viewportBox == null || !viewportBox.hasSize) return null;
    final focusY = viewportBox.size.height * 0.27;

    EloquenceBlockPlan? lastPassed;
    for (var i = 0; i < _plans.length; i++) {
      final ctx = _blockKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final topLeft = box.localToGlobal(Offset.zero, ancestor: viewportBox);
      final top = topLeft.dy;
      final bottom = top + box.size.height;
      if (focusY >= top && focusY <= bottom) {
        final fraction = box.size.height <= 0
            ? 0.0
            : ((focusY - top) / box.size.height).clamp(0.0, 1.0);
        return (plan: _plans[i], fraction: fraction);
      }
      if (top <= focusY) {
        lastPassed = _plans[i];
      }
    }
    if (lastPassed != null) {
      return (plan: lastPassed, fraction: 1.0);
    }
    return null;
  }

  void _syncActiveTone() {
    final hit = _blockAtFocusLine();
    final nextTone = hit?.plan.activeTone;
    if (nextTone != null && nextTone != _activeTone) {
      final changedDuringPlay = _isPlaying && _activeTone != null;
      setState(() => _activeTone = nextTone);
      if (changedDuringPlay && _settings.hapticCues) {
        HapticFeedback.selectionClick().ignore();
      }
    }
  }

  void _clearActiveCue() {
    _activeCue = null;
    _cueRemainingSeconds = 0;
    _cueTotalSeconds = 0;
    if (_activeCueNotifier.value != null) {
      _activeCueNotifier.value = null;
    }
  }

  /// Réarme tous les marqueurs situés sous la ligne de focus (après un retour arrière ou un scrub).
  void _rearmCuesBelowFocus() {
    _clearActiveCue();
    final viewportContext = _viewportKey.currentContext;
    if (viewportContext == null) {
      _triggeredCues.clear();
      return;
    }
    final viewportBox = viewportContext.findRenderObject() as RenderBox?;
    if (viewportBox == null || !viewportBox.hasSize) {
      _triggeredCues.clear();
      return;
    }
    final focusY = viewportBox.size.height * 0.28;
    for (var i = 0; i < _plans.length; i++) {
      final plan = _plans[i];
      if (!plan.isParagraph || plan.cues.isEmpty) continue;
      final ctx = _blockKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
      final height = box.size.height;
      for (var c = 0; c < plan.cues.length; c++) {
        final cueY = top + height * plan.cues[c].fraction;
        final id = '$i:$c';
        if (cueY > focusY - 8) {
          _triggeredCues.remove(id);
        } else {
          _triggeredCues.add(id);
        }
      }
    }
  }

  /// Déclenche le prochain marqueur [respire]/[pause]/[silence] franchissant la ligne de lecture.
  void _detectUpcomingCue() {
    if (_activeCue != null) return;
    final viewportContext = _viewportKey.currentContext;
    if (viewportContext == null) return;
    final viewportBox = viewportContext.findRenderObject() as RenderBox?;
    if (viewportBox == null || !viewportBox.hasSize) return;
    final focusY = viewportBox.size.height * 0.28;

    for (var i = 0; i < _plans.length; i++) {
      final plan = _plans[i];
      if (!plan.isParagraph || plan.cues.isEmpty) continue;
      final ctx = _blockKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero, ancestor: viewportBox).dy;
      final height = box.size.height;

      for (var c = 0; c < plan.cues.length; c++) {
        final id = '$i:$c';
        if (_triggeredCues.contains(id)) continue;
        final cue = plan.cues[c];
        final cueY = top + height * cue.fraction;
        if (cueY <= focusY && cueY >= focusY - 48) {
          _triggeredCues.add(id);
          _activeCue = cue;
          _cueTotalSeconds = cue.dwellSeconds;
          _cueRemainingSeconds = cue.dwellSeconds;
          _activeCueNotifier.value = cue.type;
          return;
        }
      }
    }
  }

  void _onTick(Duration elapsed) {
    if (!_isPlaying || !_scrollController.hasClients) return;
    final previous = _lastTick;
    _lastTick = elapsed;
    if (previous == null) return;

    final dtSeconds = (elapsed - previous).inMicroseconds / 1e6;
    if (dtSeconds <= 0 || dtSeconds > 0.5) return;
    _activeSeconds += dtSeconds;

    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) {
      _completeReading();
      return;
    }

    // Vitesse parlée strictement proportionnelle au réglage MPM choisi.
    final basePixelsPerSecond = maxScroll / _pureSpokenSeconds;

    // Détection et respiration temporisée sur chaque [respire], [pause], [silence].
    _detectUpcomingCue();

    var speedMultiplier = 1.0;
    final cue = _activeCue;
    if (cue != null && _cueTotalSeconds > 0) {
      _cueRemainingSeconds -= dtSeconds;
      if (_cueRemainingSeconds <= 0) {
        _clearActiveCue();
      } else {
        final progress =
            (1.0 - (_cueRemainingSeconds / _cueTotalSeconds)).clamp(0.0, 1.0);
        // Courbe sinusoïdale douce : freinage progressif puis reprise naturelle.
        final envelope = math.sin(math.pi * progress);
        speedMultiplier = 1.0 - (1.0 - cue.slowdownFactor) * envelope;
      }
    }

    final pixelsPerSecond = basePixelsPerSecond * speedMultiplier;
    final nextOffset = (_scrollController.offset + pixelsPerSecond * dtSeconds)
        .clamp(0.0, maxScroll);

    _scrollController.jumpTo(nextOffset);
    if (nextOffset >= maxScroll) {
      _completeReading();
    }
  }

  void _togglePlayOrCountdown() {
    if (_countdownRemaining != null) {
      // Toucher pendant le décompte démarre immédiatement.
      _cancelCountdown();
      _startPlaybackNow();
      return;
    }
    if (_isPlaying) {
      _pausePlayback();
      return;
    }
    final atStart =
        !_scrollController.hasClients || _scrollController.offset < 12;
    if (_settings.countdown && atStart) {
      _startCountdown();
    } else {
      _startPlaybackNow();
    }
  }

  void _startCountdown() {
    _cancelCountdown();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      _startPlaybackNow();
      return;
    }
    setState(() => _countdownRemaining = 3);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final next = (_countdownRemaining ?? 1) - 1;
      if (next <= 0) {
        timer.cancel();
        _countdownTimer = null;
        setState(() => _countdownRemaining = null);
        if (_settings.hapticCues) {
          HapticFeedback.lightImpact().ignore();
        }
        _startPlaybackNow();
      } else {
        setState(() => _countdownRemaining = next);
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    if (_countdownRemaining != null && mounted) {
      setState(() => _countdownRemaining = null);
    }
  }

  void _startPlaybackNow() {
    if (_finished) {
      // Si on relance depuis la fin, repartir du début.
      _finished = false;
      _activeSeconds = 0;
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
    setState(() {
      _isPlaying = true;
      _lastTick = null;
    });
    if (!_ticker.isActive) _ticker.start();
    WakelockPlus.enable().ignore();

    if (_recordArmed) {
      unawaited(_ensureRecordingRunning());
    }
  }

  void _pausePlayback() {
    _cancelCountdown();
    if (_isPlaying) {
      setState(() {
        _isPlaying = false;
        _lastTick = null;
      });
    }
    if (_ticker.isActive) _ticker.stop();
    _clearActiveCue();
    _recorder?.setPaused(true);
    WakelockPlus.disable().ignore();
  }

  Future<void> _toggleRecordArm() async {
    if (_isPlaying) return;
    if (_recordArmed) {
      setState(() {
        _recordArmed = false;
        _recordingActive = false;
      });
      await _disposeRecorder();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final recorder = (widget.recorderFactory ?? MicSpeechRecorder.new)();
    try {
      final granted = await recorder.requestPermission();
      if (!mounted) {
        await recorder.dispose();
        return;
      }
      if (!granted) {
        await recorder.dispose();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 175),
            content: Text(l10n.teleprompterMicDenied),
          ),
        );
        return;
      }
      _recorder = recorder;
      setState(() => _recordArmed = true);
    } catch (_) {
      await recorder.dispose();
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 175),
            content: Text(l10n.teleprompterMicError),
          ),
        );
      }
    }
  }

  Future<void> _ensureRecordingRunning() async {
    final recorder = _recorder;
    if (recorder == null) return;
    if (_recordingActive) {
      recorder.setPaused(false);
      return;
    }
    try {
      recorder.setPaused(false);
      await recorder.start(
        onInterrupted: () {
          if (mounted) {
            setState(() => _recordingActive = false);
          }
        },
      );
      if (mounted) setState(() => _recordingActive = true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _recordArmed = false;
          _recordingActive = false;
        });
      }
    }
  }

  Future<void> _disposeRecorder() async {
    final recorder = _recorder;
    _recorder = null;
    _recordingActive = false;
    if (recorder != null) {
      try {
        await recorder.dispose();
      } catch (_) {}
    }
  }

  void _rewindSeconds(int seconds) {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;
    final pixelsPerSecond = maxScroll / _pureSpokenSeconds;
    final target = (_scrollController.offset - pixelsPerSecond * seconds)
        .clamp(0.0, maxScroll);
    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    ).whenComplete(() {
      if (mounted) _rearmCuesBelowFocus();
    });
    _rewindFlashTimer?.cancel();
    setState(() => _showRewindFlash = true);
    _rewindFlashTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _showRewindFlash = false);
    });
  }

  void _reset({PromptAidLevel? nextAid}) {
    _pausePlayback();
    unawaited(_disposeRecorder());
    _triggeredCues.clear();
    _clearActiveCue();
    setState(() {
      _finished = false;
      _activeSeconds = 0;
      _recordArmed = false;
      _recordingActive = false;
      if (nextAid != null) {
        _settings = _settings.copyWith(aidLevel: nextAid);
        widget.onSettingsChanged?.call(_settings);
      }
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _completeReading() async {
    _pausePlayback();
    if (_finished) return;
    _finished = true;

    final elapsedSeconds = math.max(1, _activeSeconds.round());
    final averageWpm = _spokenWords > 0
        ? ((_spokenWords / elapsedSeconds) * 60).round().clamp(40, 260)
        : _settings.wpm;

    Uint8List? recordedWav;
    var savedLocally = false;
    final recorder = _recorder;
    _recorder = null;
    _recordingActive = false;
    if (recorder != null) {
      try {
        recordedWav = await recorder.stopAndEncodeWav();
        if (recordedWav != null && widget.onRecordingSaved != null) {
          await widget.onRecordingSaved!(recordedWav);
          savedLocally = true;
        }
      } catch (_) {
        // Ne jamais bloquer le débrief en cas d'erreur d'écriture audio.
      }
    }

    widget.onFinished?.call(elapsedSeconds);
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ElokentColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Theme(
          data: ElokentTheme.dark(),
          child: TeleprompterDebriefSheet(
            elapsedSeconds: elapsedSeconds,
            averageWpm: averageWpm,
            aidLevel: _settings.aidLevel,
            recordedWav: recordedWav,
            savedLocally: savedLocally,
            onDeleteRecording: widget.onRecordingDeleted,
            onRatingSelected: widget.onRatingSelected,
            onReplay: (nextAid) {
              Navigator.of(sheetContext).pop();
              _reset(nextAid: nextAid);
            },
            onDone: () {
              Navigator.of(sheetContext).pop();
              if (mounted) Navigator.of(context).maybePop();
            },
          ),
        );
      },
    );
  }

  Future<void> _openSettings() async {
    if (_isPlaying) _pausePlayback();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ElokentColors.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Theme(
          data: ElokentTheme.dark(),
          child: TeleprompterSettingsSheet(
            initial: _settings,
            recommendedWpm: _recommendedWpm,
            onChanged: (updated) {
              setState(() => _settings = updated);
              widget.onSettingsChanged?.call(updated);
            },
          ),
        );
      },
    );
  }

  void _adjustWpm(int delta) {
    final nextWpm = (_settings.wpm + delta).clamp(80, 200);
    if (nextWpm == _settings.wpm) return;
    final updated = _settings.copyWith(wpm: nextWpm);
    setState(() => _settings = updated);
    widget.onSettingsChanged?.call(updated);
  }

  void _cycleAidLevel() {
    final next = switch (_settings.aidLevel) {
      PromptAidLevel.guided => PromptAidLevel.minimal,
      PromptAidLevel.minimal => PromptAidLevel.stage,
      PromptAidLevel.stage => PromptAidLevel.guided,
    };
    final updated = _settings.copyWith(aidLevel: next);
    setState(() => _settings = updated);
    widget.onSettingsChanged?.call(updated);
  }

  String _formatClock(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelCountdown();
    _rewindFlashTimer?.cancel();
    _scrollController.removeListener(_onScrollChanged);
    _ticker.dispose();
    _scrollController.dispose();
    _progressNotifier.dispose();
    _activeCueNotifier.dispose();
    unawaited(_disposeRecorder());
    WakelockPlus.disable().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Le téléprompteur privilégie toujours le thème sombre officiel pour la concentration.
    return Theme(
      data: ElokentTheme.dark(),
      child: Builder(
        builder: (darkContext) {
          final l10n = AppLocalizations.of(darkContext)!;
          final theme = Theme.of(darkContext);
          final palette = darkContext.elokentColors;
          final size = MediaQuery.sizeOf(darkContext);
          final focusTop = size.height * 0.21;
          final focusHeight = _settings.fontSize * 2.7;
          final aidLabel = switch (_settings.aidLevel) {
            PromptAidLevel.guided => l10n.teleprompterAidGuided,
            PromptAidLevel.minimal => l10n.teleprompterAidMinimal,
            PromptAidLevel.stage => l10n.teleprompterAidStage,
          };

          final baseTextStyle = TextStyle(
            fontFamily: _settings.useSerif
                ? 'serif'
                : ElokentTheme.bodyFontFamily,
            fontWeight: FontWeight.w600,
            fontSize: _settings.fontSize,
            height: 1.48,
            color: palette.text,
          );

          final readingList = NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              // Si l'utilisateur glisse le doigt en cours de lecture, on met
              // en pause sans lutter contre son geste.
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null &&
                  _isPlaying) {
                _pausePlayback();
              }
              if (notification is ScrollEndNotification && !_isPlaying) {
                _rearmCuesBelowFocus();
              }
              return false;
            },
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _togglePlayOrCountdown,
              onDoubleTapDown: (details) =>
                  _doubleTapPosition = details.localPosition,
              onDoubleTap: () {
                final pos = _doubleTapPosition;
                if (pos != null && pos.dx < size.width * 0.45) {
                  _rewindSeconds(5);
                }
              },
              child: ListView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  _settings.narrowMargins ? 32 : 24,
                  focusTop + 10,
                  _settings.narrowMargins ? 32 : 24,
                  math.max(120.0, size.height - focusTop),
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: _settings.narrowMargins ? 420 : 580,
                      ),
                      child: EloquenceText(
                        blocks: _blocks,
                        style: baseTextStyle,
                        aidLevel: _settings.aidLevel,
                        blockKeys: _blockKeys,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );

          final maskedText = ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) {
              return const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x1F000000),
                  Color(0xFF000000),
                  Color(0xFF000000),
                  Color(0x99000000),
                  Color(0x24000000),
                ],
                stops: [0.0, 0.20, 0.44, 0.78, 1.0],
              ).createShader(rect);
            },
            child: _settings.mirrorMode
                ? Transform.flip(flipX: true, child: readingList)
                : readingList,
          );

          return Scaffold(
            backgroundColor: palette.background,
            body: Stack(
              key: _viewportKey,
              fit: StackFit.expand,
              children: [
                // 1. Surface de lecture avec spotlight de concentration
                maskedText,

                // 2. Guide optique du tiers supérieur (sans mascotte)
                Positioned(
                  top: focusTop,
                  left: 12,
                  right: 12,
                  child: IgnorePointer(
                    child: ValueListenableBuilder<EloquenceTokenType?>(
                      valueListenable: _activeCueNotifier,
                      builder: (context, activeCue, _) {
                        final showCueHint =
                            activeCue != null &&
                            _settings.aidLevel != PromptAidLevel.stage;
                        final accentColor = switch (activeCue) {
                          EloquenceTokenType.silence => palette.warning,
                          EloquenceTokenType.breath => palette.success,
                          EloquenceTokenType.pause => palette.brand,
                          _ => palette.brand,
                        };
                        final cueLabel = switch (activeCue) {
                          EloquenceTokenType.silence => l10n.markerSilence,
                          EloquenceTokenType.pause => l10n.markerPause,
                          EloquenceTokenType.breath => l10n.markerBreath,
                          _ => null,
                        };
                        final borderColor = accentColor.withValues(
                          alpha: activeCue != null
                              ? 0.65
                              : (_isPlaying ? 0.28 : 0.42),
                        );
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          height: focusHeight,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(
                              alpha: activeCue != null ? 0.09 : 0.04,
                            ),
                            border: Border.symmetric(
                              horizontal: BorderSide(color: borderColor),
                            ),
                          ),
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 2),
                                child: Icon(
                                  Icons.play_arrow_rounded,
                                  size: 16,
                                  color: borderColor,
                                ),
                              ),
                              const Spacer(),
                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 180),
                                opacity: showCueHint && cueLabel != null
                                    ? 1.0
                                    : 0.0,
                                child: cueLabel == null
                                    ? const SizedBox.shrink()
                                    : Container(
                                        margin: const EdgeInsets.only(right: 6),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accentColor.withValues(
                                            alpha: 0.18,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: accentColor.withValues(
                                              alpha: 0.5,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          cueLabel,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: accentColor,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // 3. Barre supérieure : progression fine + ton actif + chrome auto-masqué
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Barre de progression ultra-fine toujours visible
                        ValueListenableBuilder<double>(
                          valueListenable: _progressNotifier,
                          builder: (context, progress, _) {
                            return LinearProgressIndicator(
                              value: progress,
                              minHeight: 3,
                              color: palette.brand,
                              backgroundColor: palette.border.withValues(
                                alpha: 0.35,
                              ),
                            );
                          },
                        ),

                        // En-tête complet (s'efface en lecture pour zéro distraction)
                        AnimatedSize(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOut,
                          child: _isPlaying
                              ? const SizedBox.shrink()
                              : Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    6,
                                    8,
                                    4,
                                  ),
                                  child: Row(
                                    children: [
                                      IconButton(
                                        tooltip: MaterialLocalizations.of(
                                          darkContext,
                                        ).backButtonTooltip,
                                        onPressed: () =>
                                            Navigator.of(darkContext).maybePop(),
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                        ),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.title,
                                              style:
                                                  theme.textTheme.titleMedium,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              widget.author,
                                              style: theme.textTheme.bodySmall,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: _recordArmed
                                            ? l10n.teleprompterRecordingReady
                                            : l10n.teleprompterRecord,
                                        onPressed: _toggleRecordArm,
                                        icon: Icon(
                                          _recordArmed
                                              ? Icons.mic_rounded
                                              : Icons.mic_none_rounded,
                                          color: _recordArmed
                                              ? palette.error
                                              : palette.textSecondary,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.teleprompterSettings,
                                        onPressed: _openSettings,
                                        icon: const Icon(Icons.tune_rounded),
                                      ),
                                    ],
                                  ),
                                ),
                        ),

                        // Ligne télémétrie discrète + bandeau de ton actif (sticky)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                          child: Row(
                            children: [
                              if (_activeTone != null &&
                                  _settings.aidLevel != PromptAidLevel.stage)
                                Expanded(
                                  child: AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 240),
                                    child: Align(
                                      key: ValueKey(_activeTone),
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.surface.withValues(
                                            alpha: 0.85,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: palette.brand.withValues(
                                              alpha: 0.35,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          l10n.speechTone(_activeTone!),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: palette.brand,
                                                fontStyle: FontStyle.italic,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              else
                                const Spacer(),
                              const SizedBox(width: 10),
                              if (_recordArmed)
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: _recordingActive
                                              ? palette.error
                                              : palette.error.withValues(
                                                  alpha: 0.55,
                                                ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'REC',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: palette.error,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 11,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ValueListenableBuilder<double>(
                                valueListenable: _progressNotifier,
                                builder: (context, progress, _) {
                                  final estElapsed =
                                      (_estimatedTotalSeconds * progress)
                                          .round();
                                  return Text(
                                    '${_formatClock(estElapsed)} / ${_formatClock(_estimatedTotalSeconds)}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: palette.textSecondary.withValues(
                                        alpha: _isPlaying ? 0.65 : 0.9,
                                      ),
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Flash discret lors d'un retour −5 s
                if (_showRewindFlash)
                  Positioned(
                    top: focusTop + 8,
                    right: 24,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surface.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: palette.brand),
                        ),
                        child: Text(
                          l10n.teleprompterRewind,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: palette.brand,
                          ),
                        ),
                      ),
                    ),
                  ),

                // 5. Décompte optionnel 3 · 2 · 1
                if (_countdownRemaining != null)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _togglePlayOrCountdown,
                    child: Container(
                      color: palette.background.withValues(alpha: 0.78),
                      alignment: Alignment.center,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_countdownRemaining',
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontSize: 88,
                              color: palette.brand,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.teleprompterCountdownHint,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // 6. Contrôles bas : micro-pilule en immersion OU dock complet en pause
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: _isPlaying
                          ? Padding(
                              key: const ValueKey('immersion-pill'),
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.surface.withValues(
                                      alpha: 0.68,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: palette.border.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip:
                                            l10n.teleprompterRewindTooltip,
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _rewindSeconds(5),
                                        icon: const Icon(
                                          Icons.replay_5_rounded,
                                          size: 20,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: l10n.teleprompterPause,
                                        visualDensity: VisualDensity.compact,
                                        onPressed: _pausePlayback,
                                        icon: Icon(
                                          Icons.pause_rounded,
                                          size: 22,
                                          color: palette.brand,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Ralentir (−10 MPM)',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: _settings.wpm <= 80
                                            ? null
                                            : () => _adjustWpm(-10),
                                        icon: const Icon(
                                          Icons.remove_rounded,
                                          size: 18,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 2,
                                        ),
                                        child: Text(
                                          l10n.teleprompterWpmLabel(
                                            _settings.wpm,
                                          ),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: palette.text,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Accélérer (+10 MPM)',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: _settings.wpm >= 200
                                            ? null
                                            : () => _adjustWpm(10),
                                        icon: const Icon(
                                          Icons.add_rounded,
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : Container(
                              key: const ValueKey('paused-dock'),
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                10,
                                18,
                                14,
                              ),
                              decoration: BoxDecoration(
                                color: palette.surface.withValues(alpha: 0.96),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                                border: Border(
                                  top: BorderSide(color: palette.border),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Scrubber interactif pour naviguer librement en pause
                                  ValueListenableBuilder<double>(
                                    valueListenable: _progressNotifier,
                                    builder: (context, progress, _) {
                                      return SliderTheme(
                                        data: SliderTheme.of(darkContext)
                                            .copyWith(
                                              trackHeight: 3,
                                              thumbShape:
                                                  const RoundSliderThumbShape(
                                                    enabledThumbRadius: 6,
                                                  ),
                                              overlayShape:
                                                  const RoundSliderOverlayShape(
                                                    overlayRadius: 14,
                                                  ),
                                            ),
                                        child: Slider(
                                          value: progress,
                                          onChanged: (value) {
                                            if (!_scrollController.hasClients) {
                                              return;
                                            }
                                            final maxExtent = _scrollController
                                                .position
                                                .maxScrollExtent;
                                            _scrollController.jumpTo(
                                              value * maxExtent,
                                            );
                                            _rearmCuesBelowFocus();
                                          },
                                        ),
                                      );
                                    },
                                  ),

                                  // Pastilles d'état rapides (MPM + niveau d'aide + recommencer)
                                  Row(
                                    children: [
                                      _DockChip(
                                        icon: Icons.speed_rounded,
                                        label: l10n.teleprompterWpmLabel(
                                          _settings.wpm,
                                        ),
                                        onTap: _openSettings,
                                      ),
                                      const SizedBox(width: 8),
                                      _DockChip(
                                        icon: switch (_settings.aidLevel) {
                                          PromptAidLevel.guided =>
                                            Icons.visibility_rounded,
                                          PromptAidLevel.minimal =>
                                            Icons.auto_awesome_rounded,
                                          PromptAidLevel.stage =>
                                            Icons.visibility_off_outlined,
                                        },
                                        label: aidLabel,
                                        onTap: _cycleAidLevel,
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: l10n.teleprompterReset,
                                        onPressed: _reset,
                                        icon: const Icon(
                                          Icons.restart_alt_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),

                                  // Action principale : −5 s + Lecture/Reprendre + Réglages
                                  Row(
                                    children: [
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: palette.text,
                                          side: BorderSide(
                                            color: palette.border,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 14,
                                          ),
                                        ),
                                        onPressed: () => _rewindSeconds(5),
                                        icon: const Icon(
                                          Icons.replay_5_rounded,
                                          size: 20,
                                        ),
                                        label: Text(l10n.teleprompterRewind),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElokentPrimaryButton(
                                          expand: true,
                                          onPressed: _togglePlayOrCountdown,
                                          icon: Icons.play_arrow_rounded,
                                          label: _progressNotifier.value > 0.02
                                              ? l10n.teleprompterResume
                                              : l10n.teleprompterPlay,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DockChip extends StatelessWidget {
  const _DockChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Material(
      color: palette.background,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: palette.brand),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: palette.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
