import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/tongue_twister.dart';

final dictionAudioProvider = Provider<DictionAudio Function()>(
  (_) => DictionAudio.new,
);

/// Chaque prise a ses propres repères, exprimés en ms dans le fichier source.
class DictionAudio {
  final _player = AudioPlayer();
  bool _closed = false;

  Future<void> play(
    TongueTwister phrase,
    GuidedSpeed speed,
    void Function(int) highlight,
    void Function() complete,
  ) async {
    final track =
        '${phrase.slug}-${speed == GuidedSpeed.slow ? 'slow' : 'normal'}';
    final data =
        jsonDecode(await rootBundle.loadString('assets/diction/timing.json'))
            as Map;
    final starts = (data[track] as List).cast<int>();
    if (starts.length != phrase.segments.length) throw const FormatException();
    if (_closed) return;
    _player.onPositionChanged.listen((position) {
      if (!_closed) {
        highlight(starts.lastIndexWhere((ms) => ms <= position.inMilliseconds));
      }
    });
    _player.onPlayerComplete.listen((_) {
      if (!_closed) complete();
    });
    await _player.setSource(AssetSource('diction/$track.mp3'));
    if (_closed) return;
    if (speed == GuidedSpeed.fast) await _player.setPlaybackRate(1.25);
    if (!_closed) await _player.resume();
  }

  Future<void> close() async {
    _closed = true;
    await _player.dispose();
  }
}
