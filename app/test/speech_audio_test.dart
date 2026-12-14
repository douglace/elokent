import 'dart:convert';
import 'dart:typed_data';
import 'package:elokent/features/speeches/audio/speech_audio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = Uri.parse('https://example.org/audio/test/');
  final narration = fingerprint([1]);
  final archive = fingerprint([2]);
  final cues = [
    [0, 1000, 'Bonjour.'],
    [1120, 2340, 'À toi !'],
  ];
  Uint8List manifest({bool separate = false, List? custom}) => utf8.encode(
    jsonEncode({
      'text': 'id',
      'practice': {'sha256': narration, 'original': false},
      if (separate) 'listen': {'sha256': archive, 'original': true},
      'cues': custom ?? cues,
    }),
  );

  test('Une seule piste à télécharger si les deux modes coïncident', () {
    final record = SpeechAudio.parse(base, 'id', manifest());
    expect(record.tracks.length, 1);
    expect(record.cues.last.text, 'À toi !');
    expect(record.cues.last.start.inMilliseconds, 1120);
  });
  test('Archive en écoute et narration en répétition', () {
    final record = SpeechAudio.parse(base, 'id', manifest(separate: true));
    expect(record.tracks.length, 2);
    expect(record.listen.original, isTrue);
    expect(record.practice.original, isFalse);
    expect(record.practice.uri, base.resolve('$narration.mp3'));
  });
  test('Refuse un texte périmé ou un découpage incohérent', () {
    expect(
      () => SpeechAudio.parse(base, 'autre', manifest()),
      throwsFormatException,
    );
    expect(
      () => SpeechAudio.parse(
        base,
        'id',
        manifest(custom: [cues.first, cues.first]),
      ),
      throwsFormatException,
    );
    expect(
      () => SpeechAudio.parse(base, 'id', manifest(custom: [])),
      throwsFormatException,
    );
  });
}
