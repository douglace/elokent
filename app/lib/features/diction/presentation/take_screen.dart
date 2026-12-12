import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/voice_take.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../speeches/data/catalog_providers.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';
import '../../teleprompter/presentation/teleprompter_debrief_sheet.dart';
import '../data/diction_providers.dart';
import '../data/take_player.dart';
import '../data/take_recorder.dart';
import '../domain/tongue_twister.dart';

const _gap = 12.0;
const _inset = 20.0;
const _measure = 600.0;

enum _Stage { permission, countdown, recording, saving, review, error }

class TakeScreen extends ConsumerStatefulWidget {
  const TakeScreen({super.key, required this.phrase, this.take});
  final TongueTwister phrase;
  final VoiceTake? take;
  @override
  ConsumerState<TakeScreen> createState() => _TakeScreenState();
}

class _TakeScreenState extends ConsumerState<TakeScreen>
    with WidgetsBindingObserver {
  TakeRecorder? _recorder;
  TakePlayer? _player;
  VoiceTake? _selected;
  Listening? _listening;
  _Stage _stage = _Stage.review;
  int _count = 3;
  String _error = '';
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selected = widget.take;
    if (_selected == null) unawaited(_record());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    _player?.stop();
    if (_stage == _Stage.recording ||
        _stage == _Stage.countdown ||
        (_stage == _Stage.permission && state == AppLifecycleState.paused)) {
      _fail('Prise interrompue. Tu peux recommencer.');
    }
  }

  void _cancel() {
    _player?.stop();
    final recorder = _recorder;
    _recorder = null;
    if (recorder != null) unawaited(recorder.close().catchError((Object _) {}));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancel();
    super.dispose();
  }

  void _fail(String message) {
    _cancel();
    if (mounted) {
      setState(() {
        _stage = _Stage.error;
        _error = message;
      });
    }
  }

  Future<void> _record() async {
    if (_player != null || _recorder != null) return;
    setState(() {
      _stage = _Stage.permission;
      _count = 3;
    });
    final recorder = TakeRecorder();
    _recorder = recorder;
    try {
      final allowed = await recorder.request();
      if (_recorder != recorder) return;
      if (!allowed) {
        _fail(
          'Autorise le micro dans les réglages pour enregistrer ta voix. Tu peux aussi continuer sans micro.',
        );
        return;
      }
      while (_count > 0) {
        setState(() => _stage = _Stage.countdown);
        await Future<void>.delayed(const Duration(seconds: 1));
        if (_recorder != recorder) return;
        _count--;
      }
      await recorder.start(
        () {
          if (_recorder != recorder || _stage != _Stage.recording) return;
          final capture = recorder.capture;
          if (capture.finished) {
            unawaited(_finish());
          } else if (capture.seconds >= 60) {
            if (capture.heard) {
              unawaited(_finish());
            } else {
              _fail(
                'Aucune voix détectée. Rapproche-toi du micro et réessaie.',
              );
            }
          } else {
            setState(() {});
          }
        },
        () {
          if (_recorder == recorder) {
            _fail('Le micro a été interrompu. Réessaie.');
          }
        },
      );
      if (_recorder == recorder) setState(() => _stage = _Stage.recording);
    } catch (_) {
      if (_recorder == recorder) {
        _fail(
          'Micro indisponible. Vérifie les autorisations ou continue sans micro.',
        );
      }
    }
  }

  Future<void> _finish() async {
    if (_stage != _Stage.recording) return;
    final recorder = _recorder!;
    setState(() => _stage = _Stage.saving);
    final store = ref.read(localStoreProvider);
    try {
      await recorder.close();
      if (!mounted) return;
      _recorder = null;
      if (!recorder.capture.heard) {
        _fail('Aucune voix détectée. Rapproche-toi du micro et réessaie.');
        return;
      }
      await store.addTake(widget.phrase.slug, recorder.capture.wav());
      if (!mounted) return;
      ref.invalidate(takesProvider);
      await markTwisterWorked(ref, widget.phrase);
      if (!mounted) return;
      final takes = await ref.read(takesProvider.future);
      if (!mounted) return;
      _selected = takes.firstWhere(
        (t) => t.slug == widget.phrase.slug && t.latest,
      );
      setState(() => _stage = _Stage.review);
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        await _play(example: true, mine: true);
      }
    } catch (_) {
      _fail('Impossible de finaliser la prise. Vérifie l’espace disponible.');
    }
  }

  Future<void> _play({required bool example, required bool mine}) async {
    if (_player != null) return;
    final player = TakePlayer();
    _player = player;
    final store = ref.read(localStoreProvider);
    final id = _selected!.id;
    try {
      await player.play(
        slug: widget.phrase.slug,
        example: example,
        read: mine ? () => store.readTake(id) : null,
        onPhase: (value) {
          if (mounted) setState(() => _listening = value);
        },
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lecture indisponible. Réessaie.')),
        );
      }
    } finally {
      _player = null;
      if (mounted) setState(() => _listening = null);
    }
  }

  Future<void> _edit({required bool delete}) async {
    final take = _selected!;
    final store = ref.read(localStoreProvider);
    final others = ref.read(takesProvider).valueOrNull ?? [];
    final replaces = others.any(
      (t) => t.slug == take.slug && t.best && !t.first && !t.latest,
    );
    if (delete || replaces) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            delete
                ? 'Supprimer cette prise ?'
                : 'Remplacer ta meilleure prise ?',
          ),
          content: Text(
            delete
                ? 'Cette prise sera effacée de l’appareil. Ta progression sera conservée.'
                : 'L’ancienne meilleure prise sera effacée car elle n’est ni la première ni la dernière.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(delete ? 'Supprimer' : 'Remplacer'),
            ),
          ],
        ),
      );
      if (!mounted || ok != true) return;
    }
    setState(() => _editing = true);
    try {
      if (delete) {
        await store.deleteTake(take.id);
      } else {
        await store.chooseBest(take);
      }
      if (!mounted) return;
      ref.invalidate(takesProvider);
      if (delete) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modification impossible. Réessaie.')),
        );
      }
    } finally {
      if (mounted) setState(() => _editing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final ink = theme.brightness == Brightness.light
        ? palette.brandStrong
        : palette.brand;
    final capture = _recorder?.capture;
    final review = _stage == _Stage.review;
    final busy = _stage == _Stage.saving || _editing;
    final playing = _listening != null;
    final best =
        review &&
        (ref
                .watch(takesProvider)
                .valueOrNull
                ?.any((t) => t.id == _selected?.id && t.best) ??
            _selected!.best);
    final status = switch (_stage) {
      _Stage.permission => 'Accès au micro…',
      _Stage.countdown => 'Prépare-toi… $_count',
      _Stage.recording =>
        capture!.countdown != null
            ? 'Fin dans ${capture.countdown} s…'
            : capture.heard
            ? 'Je t’écoute…'
            : 'À toi de parler',
      _Stage.saving => 'Sauvegarde…',
      _Stage.error => _error,
      _Stage.review => switch (_listening) {
        Listening.example => 'Élo parle',
        Listening.pause => 'Ta voix dans une seconde…',
        Listening.mine => 'Ta voix',
        null => 'Compare ta prononciation à celle d’Élo.',
      },
    };
    return PopScope(
      canPop: !busy,
      onPopInvokedWithResult: (popped, _) {
        if (popped) {
          _stage = _Stage.error;
          _cancel();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(review ? '4 · Se réécouter' : '3 · S’enregistrer'),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _measure),
              child: ListView(
                padding: const EdgeInsets.all(_inset),
                children: [
                  Text(widget.phrase.text, style: theme.textTheme.titleLarge),
                  const SizedBox(height: _inset),
                  ElokentSurfaceCard(
                    padding: const EdgeInsets.all(_inset),
                    child: Column(
                      children: [
                        Icon(
                          review ? Icons.headphones_rounded : Icons.mic_rounded,
                          color: ink,
                        ),
                        const SizedBox(height: _gap),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            status,
                            style: theme.textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        if (_stage == _Stage.recording) ...[
                          const SizedBox(height: _gap),
                          LinearProgressIndicator(
                            value: capture!.level,
                            color: ink,
                            semanticsLabel: 'Niveau du micro',
                          ),
                          const SizedBox(height: _gap),
                          Text(
                            '00:${capture.seconds.toString().padLeft(2, "0")} / 01:00',
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: _inset),
                  if (review) ...[
                    ElokentPrimaryButton(
                      expand: true,
                      label: playing ? 'Arrêter' : 'Comparer',
                      icon: playing
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded,
                      onPressed: busy
                          ? null
                          : playing
                          ? _player!.stop
                          : () => _play(example: true, mine: true),
                    ),
                    const SizedBox(height: _gap),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: _gap,
                      children: [
                        for (final example in [true, false])
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: ink,
                            ),
                            icon: Icon(
                              example
                                  ? Icons.volume_up_rounded
                                  : Icons.person_outline,
                            ),
                            onPressed: playing || busy
                                ? null
                                : () => _play(example: example, mine: !example),
                            label: Text(example ? 'Écouter Élo' : 'Ma voix'),
                          ),
                      ],
                    ),
                    const SizedBox(height: _gap),
                    TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: ink),
                      onPressed: best || playing || busy
                          ? null
                          : () => _edit(delete: false),
                      icon: Icon(
                        best ? Icons.star_rounded : Icons.star_border_rounded,
                        color: ink,
                      ),
                      label: Text(
                        best
                            ? 'Meilleure prise'
                            : 'Définir comme meilleure prise',
                        style: TextStyle(color: ink),
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: ink),
                      onPressed: playing || busy ? null : _record,
                      icon: const Icon(Icons.mic_rounded),
                      label: const Text('Nouvelle prise'),
                    ),
                    TextButton(
                      onPressed: playing || busy
                          ? null
                          : () => _edit(delete: true),
                      style: TextButton.styleFrom(
                        foregroundColor: palette.error,
                      ),
                      child: const Text('Supprimer cette prise'),
                    ),
                  ] else ...[
                    if (_stage == _Stage.recording)
                      ElokentPrimaryButton(
                        expand: true,
                        label: 'Terminer',
                        onPressed: _finish,
                      ),
                    if (_stage == _Stage.error)
                      ElokentPrimaryButton(
                        expand: true,
                        label: 'Réessayer',
                        onPressed: _record,
                      ),
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: ink),
                      onPressed: busy ? null : () => Navigator.pop(context),
                      child: Text(
                        _stage == _Stage.error
                            ? 'Retour à l’exercice'
                            : 'Annuler',
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TakeLibrary extends ConsumerWidget {
  const TakeLibrary({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phrases = ref.watch(tongueTwistersProvider).valueOrNull ?? [];
    final catalog = ref.watch(catalogProvider).valueOrNull;
    final takes = ref.watch(takesProvider);
    final allTakes = takes.valueOrNull ?? <VoiceTake>[];
    final count = allTakes.length;
    return ElokentSurfaceCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        leading: const Icon(Icons.mic_none_rounded),
        title: const Text('Mes enregistrements'),
        subtitle: Text(
          takes.hasError
              ? 'Lecture impossible'
              : count == 0
              ? 'Aucune prise sur cet appareil'
              : count == 1
              ? '1 prise sur cet appareil'
              : '$count prises sur cet appareil',
        ),
        children: [
          for (final phrase in phrases)
            for (final take in allTakes.where((t) => t.slug == phrase.slug))
              ListTile(
                title: Text(phrase.text),
                subtitle: Text(
                  [
                    if (take.first) 'Première',
                    if (take.latest) 'Dernière',
                    if (take.best) 'Meilleure',
                    DateFormat('dd/MM/yyyy · HH:mm').format(take.date),
                  ].join(' · '),
                ),
                trailing: Icon(
                  take.best ? Icons.star_rounded : Icons.headphones_rounded,
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => TakeScreen(phrase: phrase, take: take),
                  ),
                ),
              ),
          for (final take in allTakes.where((t) => t.slug.startsWith('speech:')))
            Builder(
              builder: (context) {
                final slug = take.slug.substring('speech:'.length);
                final speech = catalog?.speech(slug);
                return ListTile(
                  title: Text(speech?.title ?? slug),
                  subtitle: Text(
                    [
                      'Discours',
                      if (take.latest) 'Dernière',
                      DateFormat('dd/MM/yyyy · HH:mm').format(take.date),
                    ].join(' · '),
                  ),
                  trailing: const Icon(Icons.headphones_rounded),
                  onTap: () async {
                    final store = ref.read(localStoreProvider);
                    final wav = await store.readTake(take.id);
                    if (!context.mounted) return;
                    await showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: ElokentColors.darkSurface,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                      builder: (sheetContext) => Theme(
                        data: ElokentTheme.dark(),
                        child: TeleprompterDebriefSheet(
                          elapsedSeconds: speech?.durationSeconds ?? 0,
                          averageWpm: speech?.wpm ?? 135,
                          aidLevel: PromptAidLevel.stage,
                          recordedWav: wav,
                          savedLocally: true,
                          onDeleteRecording: () async {
                            await store.deleteTake(take.id);
                            ref.invalidate(takesProvider);
                          },
                          onReplay: (_) => Navigator.of(sheetContext).pop(),
                          onDone: () => Navigator.of(sheetContext).pop(),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}
