import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';

import '../../diction/data/take_source.dart'
    if (dart.library.io) '../../diction/data/take_source_native.dart';

/// Encode des échantillons PCM 16 bits mono en WAV RIFF standard.
Uint8List encodePcm16Wav(Uint8List pcm, {int sampleRate = 16000}) {
  final out = Uint8List(44 + pcm.length);
  final header = ByteData.sublistView(out);
  void tag(int offset, String value) => out.setAll(offset, value.codeUnits);
  void u32(int offset, int value) =>
      header.setUint32(offset, value, Endian.little);
  void u16(int offset, int value) =>
      header.setUint16(offset, value, Endian.little);

  tag(0, 'RIFF');
  u32(4, 36 + pcm.length);
  tag(8, 'WAVEfmt ');
  u32(16, 16);
  u16(20, 1);
  u16(22, 1);
  u32(24, sampleRate);
  u32(28, sampleRate * 2);
  u16(32, 2);
  u16(34, 16);
  tag(36, 'data');
  u32(40, pcm.length);
  out.setAll(44, pcm);
  return out;
}

/// Contrat d'enregistrement audio léger pour une lecture au téléprompteur.
abstract class SpeechRecorder {
  Future<bool> requestPermission();
  Future<void> start({required void Function() onInterrupted});
  void setPaused(bool paused);
  int get recordedSeconds;
  Future<Uint8List?> stopAndEncodeWav();
  Future<void> dispose();
}

/// Enregistreur local (PCM 16 kHz mono → WAV) adapté aux discours longs
/// (jusqu'à 10 minutes), sans coupure sur les silences oratoires.
class MicSpeechRecorder implements SpeechRecorder {
  static const sampleRate = 16000;
  static const _maxBytes = sampleRate * 2 * 600; // 10 minutes max

  final AudioRecorder _mic = AudioRecorder();
  final BytesBuilder _pcm = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _audioSub;
  StreamSubscription<RecordState>? _stateSub;
  bool _paused = false;
  bool _closed = false;
  bool _started = false;
  int _capturedBytes = 0;

  @override
  int get recordedSeconds => _capturedBytes ~/ (sampleRate * 2);

  @override
  Future<bool> requestPermission() => _mic.hasPermission();

  @override
  Future<void> start({required void Function() onInterrupted}) async {
    if (_closed || _started) return;
    _started = true;
    final stream = await _mic.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: sampleRate,
        numChannels: 1,
        noiseSuppress: true,
        streamBufferSize: 3200,
      ),
    );
    if (_closed) return;
    _stateSub = _mic.onStateChanged().listen((state) {
      if (!_closed && state == RecordState.pause) onInterrupted();
    });
    _audioSub = stream.listen(
      (chunk) {
        if (_closed || _paused) return;
        if (_capturedBytes + chunk.length > _maxBytes) return;
        _pcm.add(chunk);
        _capturedBytes += chunk.length;
      },
      onError: (_) {
        if (!_closed) onInterrupted();
      },
    );
  }

  @override
  void setPaused(bool paused) {
    _paused = paused;
  }

  @override
  Future<Uint8List?> stopAndEncodeWav() async {
    await _stopStream();
    if (_capturedBytes < sampleRate) {
      // Moins de 0,5 s capturé : ne rien sauvegarder.
      return null;
    }
    return encodePcm16Wav(_pcm.takeBytes(), sampleRate: sampleRate);
  }

  Future<void> _stopStream() async {
    if (_closed) return;
    _closed = true;
    try {
      await _stateSub?.cancel();
      if (_started) await _mic.stop();
    } catch (_) {
      // Ignorer les erreurs de fermeture sur interruption système.
    } finally {
      await _audioSub?.cancel();
      await _mic.dispose();
    }
  }

  @override
  Future<void> dispose() => _stopStream();
}

/// Lecteur autonome pour la réécoute d'une prise de discours dans le débrief.
class SpeechAudioPlayer {
  final AudioPlayer _player = AudioPlayer();
  final TakeSource _source = TakeSource();
  bool _loaded = false;
  bool _disposed = false;

  Stream<Duration> get onPositionChanged => _player.onPositionChanged;
  Stream<Duration> get onDurationChanged => _player.onDurationChanged;
  Stream<PlayerState> get onPlayerStateChanged => _player.onPlayerStateChanged;

  Future<void> load(Uint8List wav) async {
    if (_disposed) return;
    final source = await _source.prepare(wav);
    if (_disposed) return;
    await _player.setSource(source);
    _loaded = true;
  }

  Future<void> play() async {
    if (!_loaded || _disposed) return;
    await _player.resume();
  }

  Future<void> pause() async {
    if (!_loaded || _disposed) return;
    await _player.pause();
  }

  Future<void> seek(Duration position) async {
    if (!_loaded || _disposed) return;
    await _player.seek(position);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await _player.dispose();
    } finally {
      await _source.clear();
    }
  }
}
