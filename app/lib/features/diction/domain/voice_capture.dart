import 'dart:math';
import 'dart:typed_data';

/// Mono PCM 16 bits. Les délais suivent le son capturé, même si l'interface ralentit.
class VoiceCapture {
  static const rate = 16000;
  static const _frame = rate ~/ 50; // 20 ms
  static const _limit = 4 * rate;
  static const _preRoll = rate ~/ 4;
  static const _minSpeech = rate ~/ 6;
  final _pcm = BytesBuilder(copy: false);
  int _samples = 0, _lastSound = 0, _voiced = 0, _firstSound = 0;
  double _energy = 0, level = 0;
  bool get heard => _voiced >= _minSpeech;
  int get seconds => _samples ~/ rate;
  int get _silence => _samples - _lastSound;
  bool get finished => heard && _silence >= _limit;
  int? get countdown =>
      heard && _silence >= 2 * rate ? max(0, 4 - _silence ~/ rate) : null;

  void add(Uint8List bytes) {
    if (finished) return;
    final data = ByteData.sublistView(bytes);
    _pcm.add(bytes);
    for (int i = 0; i + 1 < bytes.length; i += 2) {
      final sample = data.getInt16(i, Endian.little) / 32768;
      _energy += sample * sample;
      _samples++;
      if (_samples % _frame != 0) continue;
      final rms = sqrt(_energy / _frame);
      _energy = 0;
      level = min(1, sqrt(rms * 6));
      // Seuil d'activité de -42 dBFS. Ignorer les clics isolés.
      if (rms > 0.008) {
        if (!heard && _silence > rate ~/ 5) _voiced = 0;
        if (_voiced == 0) _firstSound = _samples - _frame;
        _voiced += _frame;
        _lastSound = _samples;
      }
      if (finished) break;
    }
  }

  Uint8List wav() {
    if (!heard) throw StateError('Aucune parole détectée');
    final pcm = Uint8List.sublistView(
      _pcm.takeBytes(),
      max(0, _firstSound - _preRoll) * 2,
      min(_samples, _lastSound + _preRoll) * 2,
    );
    final out = Uint8List(44 + pcm.length);
    final h = ByteData.sublistView(out);
    void tag(int offset, String value) => out.setAll(offset, value.codeUnits);
    void u32(int offset, int value) =>
        h.setUint32(offset, value, Endian.little);
    void u16(int offset, int value) =>
        h.setUint16(offset, value, Endian.little);
    tag(0, 'RIFF');
    u32(4, 36 + pcm.length);
    tag(8, 'WAVEfmt ');
    u32(16, 16);
    u16(20, 1);
    u16(22, 1);
    u32(24, rate);
    u32(28, rate * 2);
    u16(32, 2);
    u16(34, 16);
    tag(36, 'data');
    u32(40, pcm.length);
    out.setAll(44, pcm);
    return out;
  }
}
