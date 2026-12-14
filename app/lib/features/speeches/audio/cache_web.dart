import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

Future<web.Cache> _cache() =>
    web.window.caches.open('elokent-speech-v1').toDart;
JSString _request(String key) =>
    Uri.base.resolve('/offline-speech/$key').toString().toJS;
Future<Uint8List?> readAudio(String key) async {
  final response = await (await _cache()).match(_request(key)).toDart;
  if (response == null) return null;
  return (await response.arrayBuffer().toDart).toDart.asUint8List();
}

Future<void> saveAudio(String key, Uint8List data) async {
  await (await _cache()).put(_request(key), web.Response(data.toJS)).toDart;
}

Future<void> removeAudio(String key) async {
  await (await _cache()).delete(_request(key)).toDart;
}
