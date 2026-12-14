import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../audio/speech_audio.dart';
import '../domain/catalog.dart';

class SpeechAudioSheet extends StatefulWidget {
  const SpeechAudioSheet({super.key, required this.speech});
  final Speech speech;
  @override
  State<SpeechAudioSheet> createState() => _SpeechAudioSheetState();
}

class _SpeechAudioSheetState extends State<SpeechAudioSheet>
    with WidgetsBindingObserver {
  late final library = AudioLibrary(widget.speech);
  final player = AudioPlayer();
  final subscriptions = <StreamSubscription<dynamic>>[];
  SpeechAudio? audio;
  Timer? timer;
  String? prepared;
  int interruption = 0;
  bool guided = false,
      automatic = false,
      playing = false,
      turn = false,
      busy = false;
  int index = 0;
  Duration position = Duration.zero, duration = Duration.zero;
  String? error;
  AudioCue get cue => audio!.cues[index];
  SpeechTrack get track => guided ? audio!.practice : audio!.listen;
  bool get last => index == audio!.cues.length - 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    player.positionUpdater = TimerPositionUpdater(
      getPosition: player.getCurrentPosition,
      interval: const Duration(milliseconds: 50),
    );
    subscriptions.add(
      player.onPositionChanged.listen((p) {
        if (!mounted || !playing) return;
        if (guided) {
          if (p >= cue.end) finish();
        } else if (position.inSeconds != p.inSeconds) {
          setState(() => position = p);
        }
      }),
    );
    subscriptions.add(
      player.onDurationChanged.listen((d) {
        if (mounted) setState(() => duration = d);
      }),
    );
    subscriptions.add(
      player.onPlayerComplete.listen((_) {
        if (mounted && playing) finish();
      }),
    );
    load();
  }

  Future<void> load() async {
    setState(() => error = null);
    try {
      final result = await library.load();
      if (mounted) setState(() => audio = result);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Audio indisponible. Le texte reste accessible.',
        );
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      interruption++;
      pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    for (final sub in subscriptions) {
      sub.cancel();
    }
    library.client.close();
    player.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
    } catch (_) {
      prepared = null;
      if (mounted) {
        setState(() {
          playing = false;
          error =
              'Action impossible. Vérifie ta connexion et l’espace disponible.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void schedule() {
    timer?.cancel();
    if (!automatic || !turn || last) return;
    timer = Timer(cue.end - cue.start, () => play(index + 1));
  }

  Future<void> finish() async {
    if (!playing) return;
    setState(() {
      playing = false;
      turn = guided;
      position = Duration.zero;
    });
    if (guided) {
      await player.pause();
      if (mounted) schedule();
    }
  }

  Future<void> pause() async {
    timer?.cancel();
    setState(() {
      playing = false;
      turn = false;
    });
    await player.pause();
  }

  Future<void> play(int next) => run(() async {
    final request = interruption;
    await pause();
    if (!mounted || interruption != request) return;
    setState(() => index = next);
    final bytes = library.local[track.digest];
    final source = bytes == null
        ? UrlSource(track.uri.toString())
        : BytesSource(bytes, mimeType: 'audio/mpeg');
    final start = guided ? cue.start : position;
    final key = '${track.digest}:${bytes != null}';
    if (prepared != key) {
      prepared = null;
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(source);
      prepared = key;
    }
    if (!mounted || interruption != request) return;
    await player.seek(start);
    if (!mounted || interruption != request) return;
    setState(() => playing = true);
    await player.resume();
  });

  String clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, "0")}';

  @override
  Widget build(BuildContext context) {
    final colors = context.elokentColors;
    final type = Theme.of(context).textTheme;
    final data = audio;
    final saved = library.local.isNotEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(widget.speech.title, style: type.titleLarge),
                ),
                IconButton(
                  tooltip: 'Fermer',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (error != null)
              Text(
                error!,
                style: type.bodyMedium?.copyWith(color: colors.error),
              ),
            if (data == null)
              if (error == null)
                const LinearProgressIndicator()
              else
                TextButton(onPressed: load, child: const Text('Réessayer'))
            else ...[
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Écoute libre')),
                  ButtonSegment(value: true, label: Text('Répétition guidée')),
                ],
                selected: {guided},
                onSelectionChanged: busy
                    ? null
                    : (v) => run(() async {
                        await pause();
                        if (mounted) {
                          setState(() {
                            guided = v.single;
                            index = 0;
                            position = Duration.zero;
                            duration = Duration.zero;
                          });
                        }
                      }),
              ),
              const SizedBox(height: 12),
              Text(
                '${track.label} · ${saved ? "Hors connexion disponible" : "En ligne"}',
                style: type.labelLarge?.copyWith(color: colors.readingBrand),
              ),
              if (guided) ...[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enchaînement automatique'),
                  value: automatic,
                  onChanged: (v) {
                    setState(() => automatic = v);
                    schedule();
                  },
                ),
                Text(
                  'Phrase ${index + 1} sur ${data.cues.length} · ${turn
                      ? "À toi de répéter"
                      : playing
                      ? "Écoute"
                      : "À ton rythme"}',
                  semanticsLabel: turn ? 'À toi de répéter' : null,
                ),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    cue.text,
                    style: type.headlineSmall?.copyWith(
                      color: colors.readingBrand,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      tooltip: 'Précédente',
                      onPressed: busy || index == 0
                          ? null
                          : () => play(index - 1),
                      icon: const Icon(Icons.skip_previous_rounded),
                    ),
                    FilledButton.icon(
                      onPressed: busy
                          ? null
                          : playing
                          ? () => run(pause)
                          : () => play(index),
                      icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                      label: Text(
                        playing
                            ? 'Pause'
                            : turn
                            ? 'Réécouter'
                            : 'Écouter',
                      ),
                    ),
                    TextButton(
                      onPressed: busy ? null : () => play(last ? 0 : index + 1),
                      child: Text(last ? 'Recommencer' : 'Suivant'),
                    ),
                  ],
                ),
              ] else ...[
                if (data.listen != data.practice)
                  const Text(
                    'L’archive diffère du texte. La répétition suit le texte affiché.',
                  ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: duration.inMilliseconds > 0
                      ? (position.inMilliseconds / duration.inMilliseconds)
                            .clamp(0, 1)
                      : 0,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: busy
                      ? null
                      : playing
                      ? () => run(pause)
                      : () => play(0),
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  label: Text(
                    '${playing
                        ? "Pause"
                        : position == Duration.zero
                        ? "Écouter"
                        : "Reprendre"} · ${clock(position)}${duration == Duration.zero ? "" : " / ${clock(duration)}"}',
                  ),
                ),
              ],
              if (busy) const LinearProgressIndicator(),
              TextButton.icon(
                onPressed: busy
                    ? null
                    : () => run(() async {
                        await pause();
                        if (saved) {
                          await library.delete(data);
                        } else {
                          await library.download(data);
                        }
                      }),
                icon: Icon(
                  saved ? Icons.delete_outline : Icons.file_download_outlined,
                ),
                label: Text(
                  saved
                      ? 'Retirer le téléchargement'
                      : 'Télécharger pour les deux modes',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
