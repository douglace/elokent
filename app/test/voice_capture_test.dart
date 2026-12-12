import 'dart:math';
import 'dart:typed_data';

import 'package:elokent/features/diction/domain/voice_capture.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List tone(int ms) {
  final data = Int16List(VoiceCapture.rate * ms ~/ 1000);
  for (var i = 0; i < data.length; i++) {
    data[i] = (6000 * sin(2 * pi * 220 * i / VoiceCapture.rate)).round();
  }
  return data.buffer.asUint8List();
}

Uint8List quiet(int ms) => Uint8List(VoiceCapture.rate * 2 * ms ~/ 1000);

void main() {
  test('silence initial et clic isolé ne valident rien', () {
    final c = VoiceCapture()
      ..add(quiet(5000))
      ..add(tone(40))
      ..add(quiet(5000));
    expect(c.heard, isFalse);
    expect(c.finished, isFalse);
    expect(c.countdown, isNull);
    expect(c.wav, throwsStateError);
  });
  test(
    'reprise après trois secondes, arrêt à quatre et coupe du silence final',
    () {
      final c = VoiceCapture()
        ..add(tone(1000))
        ..add(quiet(2000));
      expect(c.countdown, 2);
      c.add(quiet(1000));
      expect(c.countdown, 1);
      c.add(tone(500));
      expect(c.countdown, isNull);
      c.add(quiet(3980));
      expect(c.finished, isFalse);
      c.add(quiet(20));
      expect(c.finished, isTrue);
      final wav = c.wav();
      expect(String.fromCharCodes(wav.take(4)), 'RIFF');
      expect(wav.length, 44 + quiet(4750).length);
      expect(
        ByteData.sublistView(wav).getUint32(40, Endian.little),
        wav.length - 44,
      );
    },
  );
}
