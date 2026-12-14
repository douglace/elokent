import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../domain/catalog.dart';
import 'cache_io.dart' if (dart.library.js_interop) 'cache_web.dart';

const audioOrigin = String.fromEnvironment('ELOKENT_AUDIO_URL');
const audioEnabled =
    audioOrigin != '' || bool.fromEnvironment('ELOKENT_WEB_AUDIO') && kIsWeb;
String fingerprint(List<int> bytes) => sha256.convert(bytes).toString();
String textId(Speech speech) => fingerprint(utf8.encode(speech.content));

class AudioCue {
  const AudioCue(this.text, this.start, this.end);
  final String text;
  final Duration start, end;
}

class SpeechTrack {
  SpeechTrack(this.uri, this.digest, this.original);
  final Uri uri;
  final String digest;
  final bool original;
  String get label => original ? 'Voix originale' : 'Narration IA';
}

class SpeechAudio {
  SpeechAudio(this.listen, this.practice, this.cues);
  final SpeechTrack listen, practice;
  final List<AudioCue> cues;
  Iterable<SpeechTrack> get tracks => {listen, practice};

  factory SpeechAudio.parse(Uri base, String id, Uint8List data) {
    final json = jsonDecode(utf8.decode(data)) as Map<String, dynamic>;
    if (json['text'] != id) {
      throw const FormatException('Version du texte différente');
    }
    SpeechTrack track(String key) {
      final hash = json[key]['sha256'] as String;
      if (!RegExp(r'^[a-f0-9]{64}$').hasMatch(hash)) {
        throw const FormatException('Empreinte invalide');
      }
      return SpeechTrack(
        base.resolve('$hash.mp3'),
        hash,
        json[key]['original'] == true,
      );
    }

    final practice = track('practice');
    final listen = json['listen'] == null ? practice : track('listen');
    final cues = <AudioCue>[];
    for (final entry in json['cues'] as List) {
      final start = Duration(milliseconds: entry[0] as int);
      final end = Duration(milliseconds: entry[1] as int);
      final text = entry[2] as String;
      if (start.isNegative ||
          end <= start ||
          text.trim().isEmpty ||
          (cues.isNotEmpty && start < cues.last.end)) {
        throw const FormatException('Découpage invalide');
      }
      cues.add(AudioCue(text, start, end));
    }
    if (cues.isEmpty) throw const FormatException('Aucune phrase');
    return SpeechAudio(listen, practice, cues);
  }
}

class AudioLibrary {
  AudioLibrary(
    Speech speech, {
    http.Client? client,
    String origin = audioOrigin,
  }) : client = client ?? http.Client(),
       id = textId(speech),
       base = Uri.parse(
         origin.isEmpty && kIsWeb
             ? Uri.base.resolve('audio/').toString()
             : '${origin.replaceFirst(RegExp(r"/+$"), "")}/',
       ).resolve('${speech.slug}/');
  final String id;
  final Uri base;
  final http.Client client;
  String get key => '$id.json';
  late Uint8List manifest;
  final local = <String, Uint8List>{};

  Future<Uint8List> fetch(Uri uri) async {
    final response = await client.get(uri).timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) {
      throw const FormatException('Piste indisponible');
    }
    return response.bodyBytes;
  }

  Future<SpeechAudio> load() async {
    try {
      final saved = await readAudio(key);
      if (saved != null) {
        final record = SpeechAudio.parse(base, id, saved);
        for (final track in record.tracks) {
          final bytes = await readAudio(track.digest);
          if (bytes == null || fingerprint(bytes) != track.digest) {
            throw const FormatException('Téléchargement incomplet');
          }
          local[track.digest] = bytes;
        }
        manifest = saved;
        return record;
      }
    } catch (_) {
      // Le stockage peut être inaccessible en navigation privée.
      local.clear();
    }
    manifest = await fetch(base.resolve('index.json'));
    return SpeechAudio.parse(base, id, manifest);
  }

  Future<void> download(SpeechAudio record) async {
    final files = <String, Uint8List>{};
    try {
      for (final track in record.tracks) {
        final bytes = await fetch(track.uri);
        if (fingerprint(bytes) != track.digest) {
          throw const FormatException('Piste incomplète');
        }
        files[track.digest] = bytes;
        await saveAudio(track.digest, bytes);
      }
      // La présence de l’index valide le lot complet des deux modes.
      await saveAudio(key, manifest);
      local.addAll(files);
    } catch (_) {
      for (final digest in files.keys) {
        await removeAudio(digest);
      }
      rethrow;
    }
  }

  Future<void> delete(SpeechAudio record) async {
    await removeAudio(key);
    for (final track in record.tracks) {
      await removeAudio(track.digest);
    }
    local.clear();
  }
}
