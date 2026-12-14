import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../pedagogy/data/pedagogy_providers.dart';
import '../../pedagogy/domain/pedagogy_models.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../../teleprompter/data/speech_recorder.dart';

/// Mode « Déclamer » : dire une même citation avec deux intentions contrastées
/// pour prendre conscience du pouvoir de l'intonation et du silence.
class DeclaimScreen extends ConsumerStatefulWidget {
  const DeclaimScreen({super.key, this.recorderFactory});

  final SpeechRecorder Function()? recorderFactory;

  @override
  ConsumerState<DeclaimScreen> createState() => _DeclaimScreenState();
}

class _DeclaimScreenState extends ConsumerState<DeclaimScreen> {
  int _index = 0;
  int _step = 1; // 1 = intention A, 2 = intention B, 3 = comparaison / bilan
  bool _recording = false;
  SpeechRecorder? _recorder;
  SpeechAudioPlayer? _player;
  int? _playingSlot; // 1 ou 2
  Uint8List? _takeA;
  Uint8List? _takeB;

  @override
  void dispose() {
    unawaited(_cleanup());
    super.dispose();
  }

  Future<void> _cleanup() async {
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

  Future<void> _toggleRecord(Quote quote) async {
    if (_recording) {
      final rec = _recorder;
      _recorder = null;
      setState(() => _recording = false);
      if (rec != null) {
        final wav = await rec.stopAndEncodeWav();
        if (!mounted) return;
        setState(() {
          if (_step == 1) {
            _takeA = wav;
            _step = 2;
          } else {
            _takeB = wav;
            _step = 3;
          }
        });
        if (_step == 3) {
          unawaited(_saveSession(quote));
        }
      }
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final recorder = (widget.recorderFactory ?? MicSpeechRecorder.new)();
    try {
      final allowed = await recorder.requestPermission();
      if (!mounted) {
        await recorder.dispose();
        return;
      }
      if (!allowed) {
        await recorder.dispose();
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Micro refusé : tu peux quand même déclamer à voix haute sans enregistrer.',
            ),
          ),
        );
        return;
      }
      _recorder = recorder;
      await recorder.start(
        onInterrupted: () {
          if (mounted) setState(() => _recording = false);
        },
      );
      if (mounted) setState(() => _recording = true);
    } catch (_) {
      await recorder.dispose();
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Micro indisponible : continue simplement à voix haute.'),
          ),
        );
      }
    }
  }

  Future<void> _markStepDoneWithoutMic(Quote quote) async {
    if (_step == 1) {
      setState(() => _step = 2);
    } else if (_step == 2) {
      setState(() => _step = 3);
      await _saveSession(quote);
    }
  }

  Future<void> _playSlot(int slot, Uint8List? wav) async {
    if (wav == null || wav.isEmpty) return;
    if (_playingSlot == slot) {
      await _player?.pause();
      if (mounted) setState(() => _playingSlot = null);
      return;
    }
    await _player?.dispose();
    final player = SpeechAudioPlayer();
    _player = player;
    try {
      await player.load(wav);
      if (!mounted) return;
      setState(() => _playingSlot = slot);
      await player.play();
    } catch (_) {
      if (mounted) setState(() => _playingSlot = null);
    }
  }

  Future<void> _saveSession(Quote quote) async {
    final now = DateTime.now();
    await ref
        .read(localStoreProvider)
        .saveSession(
          PracticeSession(
            id: 'declaim-${quote.slug}-${now.millisecondsSinceEpoch}',
            kind: SessionKind.exercise,
            sourceId: 'declaim:${quote.slug}',
            status: SessionStatus.completed,
            startedAt: now.subtract(const Duration(seconds: 30)),
            completedAt: now,
            localDate: now.toIso8601String().substring(0, 10),
            activeSeconds: 30,
            skills: const [Skill.voice, Skill.presence],
          ),
        );
    ref.invalidate(sessionsProvider);
  }

  void _selectQuote(int nextIndex) {
    unawaited(_cleanup());
    setState(() {
      _index = nextIndex;
      _step = 1;
      _recording = false;
      _playingSlot = null;
      _takeA = null;
      _takeB = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final quotes = ref.watch(quotesProvider).valueOrNull ?? const <Quote>[];

    if (quotes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Déclamer')),
        body: ref.watch(quotesProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : const EmptyState(
                icon: Icons.format_quote_rounded,
                title: 'Aucune citation disponible',
              ),
      );
    }

    final safeIndex = _index % quotes.length;
    final quote = quotes[safeIndex];
    final currentTone = _step == 1 ? quote.defaultTone : quote.contrastTone;

    return Scaffold(
      appBar: AppBar(
        title: Text('Déclamer · ${safeIndex + 1} / ${quotes.length}'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Text(
                  'DÉFI DES 2 INTENTIONS',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: palette.brand,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Dis la même phrase avec deux intentions opposées pour sentir l’effet de ton intonation.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                ElokentSurfaceCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TagChip(label: quote.theme),
                      const SizedBox(height: 14),
                      Text(
                        '« ${quote.text} »',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '— ${quote.author}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: palette.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                if (_step < 3) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.brandSoft.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: palette.brand.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _step == 1
                              ? '1re intention · Version conseillée'
                              : '2e intention · Version contrastée',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: palette.brand,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentTone,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _step == 1
                              ? 'Prends une inspiration, puis dis la citation à voix haute avec cette couleur.'
                              : 'Même texte, énergie opposée : change ton débit, ton volume et ton regard.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElokentPrimaryButton(
                    expand: true,
                    icon: _recording ? Icons.stop_rounded : Icons.mic_rounded,
                    label: _recording
                        ? 'Terminer cette prise'
                        : 'S’enregistrer (${_step == 1 ? '1/2' : '2/2'})',
                    onPressed: () => _toggleRecord(quote),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: _recording
                        ? null
                        : () => _markStepDoneWithoutMic(quote),
                    child: Text(
                      _step == 1
                          ? 'Je l’ai dite à voix haute → 2e intention'
                          : 'Je l’ai dite à voix haute → Terminer',
                    ),
                  ),
                ] else ...[
                  ElokentSurfaceCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                'Deux intentions explorées !',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Laquelle rend le sens le plus vivant ? Notice comment le silence et le timbre changent l’impact des mêmes mots.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.45,
                          ),
                        ),
                        if (_takeA != null || _takeB != null) ...[
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (_takeA != null)
                                OutlinedButton.icon(
                                  onPressed: () => _playSlot(1, _takeA),
                                  icon: Icon(
                                    _playingSlot == 1
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                  label: Text('1 · ${quote.defaultTone}'),
                                ),
                              if (_takeB != null)
                                OutlinedButton.icon(
                                  onPressed: () => _playSlot(2, _takeB),
                                  icon: Icon(
                                    _playingSlot == 2
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                  ),
                                  label: Text('2 · ${quote.contrastTone}'),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElokentPrimaryButton(
                    expand: true,
                    trailingIcon: Icons.chevron_right_rounded,
                    label: 'Citation suivante',
                    onPressed: () => _selectQuote((safeIndex + 1) % quotes.length),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _selectQuote(
                          (safeIndex - 1 + quotes.length) % quotes.length,
                        ),
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: const Text('Précédente'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () =>
                            _selectQuote((safeIndex + 1) % quotes.length),
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.chevron_right_rounded),
                        label: const Text('Autre citation'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
