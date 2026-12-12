import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';

class TakeSource {
  Future<Source> prepare(Uint8List wav) async =>
      BytesSource(wav, mimeType: 'audio/wav');
  Future<void> clear() async {}
}
