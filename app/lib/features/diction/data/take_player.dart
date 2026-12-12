import 'dart:async';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'take_source.dart' if (dart.library.io) 'take_source_native.dart';

enum Listening { example, pause, mine }

/// Une seule sortie audio. L'arrêt interrompt aussi la pause de comparaison.
class TakePlayer {
  final _audio = AudioPlayer();
  final _source = TakeSource();
  final _stop = Completer<void>();

  Future<void> play({
    required String slug,
    required bool example,
    required Future<Uint8List> Function()? read,
    required void Function(Listening) onPhase,
  }) async {
    try {
      if (example) {
        onPhase(Listening.example);
        await _listen(AssetSource('diction/$slug-normal.mp3'));
        if (read != null && !_stop.isCompleted) {
          onPhase(Listening.pause);
          await Future.any([
            _stop.future,
            Future<void>.delayed(const Duration(seconds: 1)),
          ]);
        }
      }
      if (read != null && !_stop.isCompleted) {
        onPhase(Listening.mine);
        final bytes = await read();
        if (!_stop.isCompleted) await _listen(await _source.prepare(bytes));
      }
    } finally {
      try {
        await _audio.dispose();
      } finally {
        await _source.clear();
      }
    }
  }

  Future<void> _listen(Source source) async {
    if (_stop.isCompleted) return;
    final done = Completer<void>();
    final sub = _audio.onPlayerComplete.listen((_) {
      if (!done.isCompleted) done.complete();
    });
    try {
      await _audio.setSource(source);
      if (_stop.isCompleted) return;
      await _audio.resume();
      await Future.any([done.future, _stop.future]);
    } finally {
      await sub.cancel();
    }
  }

  void stop() {
    if (!_stop.isCompleted) _stop.complete();
  }
}
