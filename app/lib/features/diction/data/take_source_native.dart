import 'dart:io';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

/// Un fichier par lecture, effacé dès que le lecteur est libéré.
class TakeSource {
  Directory? _directory;
  Future<Source> prepare(Uint8List wav) async {
    final dir = await (await getTemporaryDirectory()).createTemp('elo-');
    _directory = dir;
    final file = await File('${dir.path}/prise.wav').writeAsBytes(wav);
    return DeviceFileSource(file.path, mimeType: 'audio/wav');
  }

  Future<void> clear() async {
    final dir = _directory;
    _directory = null;
    if (dir != null && await dir.exists()) await dir.delete(recursive: true);
  }
}
