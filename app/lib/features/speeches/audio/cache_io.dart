import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

Future<File> _file(String key) async {
  final dir = await getApplicationSupportDirectory();
  return File('${dir.path}/speech-audio/$key');
}

Future<Uint8List?> readAudio(String key) async {
  final file = await _file(key);
  return await file.exists() ? file.readAsBytes() : null;
}

Future<void> saveAudio(String key, Uint8List data) async {
  final file = await _file(key);
  await file.parent.create(recursive: true);
  final partial = File('${file.path}.partial');
  await partial.writeAsBytes(data, flush: true);
  await partial.rename(file.path);
}

Future<void> removeAudio(String key) async {
  final file = await _file(key);
  if (await file.exists()) await file.delete();
}
