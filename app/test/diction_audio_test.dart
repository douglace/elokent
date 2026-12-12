import 'dart:convert';
import 'dart:io';

import 'package:elokent/core/domain/models.dart';
import 'package:elokent/features/diction/data/diction_audio.dart';
import 'package:elokent/features/diction/data/diction_providers.dart';
import 'package:elokent/features/diction/domain/tongue_twister.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/memory_store.dart';

class _Audio implements DictionAudio {
  late void Function() finish;
  late GuidedSpeed speed;
  bool closed = false;

  @override
  Future<void> play(
    TongueTwister phrase,
    GuidedSpeed value,
    void Function(int) highlight,
    void Function() complete,
  ) async {
    speed = value;
    finish = complete;
    highlight(0);
  }

  @override
  Future<void> close() async => closed = true;
}

void main() {
  testWidgets('Écoute, arrêt et lecture accompagnée', (tester) async {
    late _Audio audio;
    final store = await launchApp(
      tester,
      extraOverrides: [
        dictionAudioProvider.overrideWithValue(() => audio = _Audio()),
      ],
    );
    await openTab(tester, 'Diction');
    await tapVisible(tester, find.text("Ton thé t'a-t-il ôté ta toux ?"));
    await tapVisible(tester, find.text('Écouter l’exemple'));
    audio.finish();
    await tester.pumpAndSettle();
    expect(audio.closed, isTrue);
    expect(store.sessions, isEmpty);
    await tapVisible(tester, find.text('Voix d’Élo pendant ma lecture'));
    expect(
      Preferences.fromJson(store.preferences!.toJson()).dictionVoice,
      isTrue,
    );
    await tapVisible(tester, find.text('Lire avec Élo'));
    final stopped = audio;
    await tapVisible(tester, find.text('Lent'));
    stopped.finish();
    expect(stopped.closed, isTrue);
    expect(store.sessions, isEmpty);
    await tapVisible(tester, find.text('Lire avec Élo'));
    expect(audio.speed, GuidedSpeed.slow);
    audio.finish();
    await tester.pumpAndSettle();
    expect(store.sessions.length, 1);
  });

  test('Deux pistes et des repères par phrase', () async {
    final timing =
        jsonDecode(File('assets/diction/timing.json').readAsStringSync())
            as Map;
    final phrases = await loadTongueTwisters(DiskBundle());
    for (final phrase in phrases) {
      for (final mode in ['normal', 'slow']) {
        final key = '${phrase.slug}-$mode';
        expect(File('assets/diction/$key.mp3').lengthSync(), greaterThan(0));
        final starts = (timing[key] as List).cast<int>();
        expect(starts.length, phrase.segments.length);
        expect(starts.first, greaterThanOrEqualTo(0));
        for (var i = 1; i < starts.length; i++) {
          expect(starts[i], greaterThan(starts[i - 1]), reason: key);
        }
      }
    }
  });
}
