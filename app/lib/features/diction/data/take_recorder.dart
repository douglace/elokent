import 'dart:async';
import 'dart:typed_data';
import 'package:record/record.dart';
import '../domain/voice_capture.dart';

class TakeRecorder {
  final _mic = AudioRecorder();
  final capture = VoiceCapture();
  StreamSubscription<Uint8List>? _audio;
  StreamSubscription<RecordState>? _state;
  bool _closed = false;
  Future<bool> request() => _mic.hasPermission();

  Future<void> start(
    void Function() update,
    void Function() interrupted,
  ) async {
    final stream = await _mic.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: VoiceCapture.rate,
        numChannels: 1,
        noiseSuppress: true,
        streamBufferSize: 1600,
      ),
    );
    if (_closed) return;
    _state = _mic.onStateChanged().listen((state) {
      if (!_closed && state == RecordState.pause) interrupted();
    });
    _audio = stream.listen(
      (chunk) {
        if (_closed) return;
        capture.add(chunk);
        update();
      },
      onError: (_) {
        if (!_closed) interrupted();
      },
      onDone: () {
        if (!_closed) interrupted();
      },
    );
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await _state?.cancel();
      if (_audio != null) await _mic.stop();
    } finally {
      await _audio?.cancel();
      await _mic.dispose();
    }
  }
}
