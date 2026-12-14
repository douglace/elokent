import 'dart:typed_data';

import 'package:elokent/features/teleprompter/data/speech_recorder.dart';
import 'package:elokent/features/teleprompter/presentation/teleprompter_screen.dart';
import 'package:elokent/features/teleprompter/presentation/teleprompter_settings_sheet.dart';
import 'package:elokent/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSpeechRecorder implements SpeechRecorder {
  _FakeSpeechRecorder({this.grantPermission = true});

  final bool grantPermission;
  bool started = false;
  bool paused = false;
  bool disposed = false;

  @override
  int get recordedSeconds => started ? 5 : 0;

  @override
  Future<bool> requestPermission() async => grantPermission;

  @override
  Future<void> start({required void Function() onInterrupted}) async {
    started = true;
  }

  @override
  void setPaused(bool value) {
    paused = value;
  }

  @override
  Future<Uint8List?> stopAndEncodeWav() async {
    if (!started) return null;
    return encodePcm16Wav(Uint8List(32000));
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

const _sampleSpeech = '''
> [Ton : calme et posé]

[respire] Avant même le premier mot, [pause] il y a le **silence**. [silence]
Beaucoup pensent qu'il faut parler vite pour paraître sûr de soi.

> [Ton : ferme et engagé]

[respire] Aujourd'hui, prenez simplement le temps d'être **présent**, un mot après l'autre. [silence]
''';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('Le prompteur suit le thème $brightness', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: const TeleprompterScreen(
            title: 'Test',
            author: 'Elokent',
            content: _sampleSpeech,
          ),
        ),
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).brightness,
        brightness,
      );
    });
  }
  test('encodePcm16Wav produces valid RIFF WAVE header', () {
    final pcm = Uint8List(3200);
    final wav = encodePcm16Wav(pcm, sampleRate: 16000);
    expect(wav.length, 44 + 3200);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
    expect(String.fromCharCodes(wav.sublist(36, 40)), 'data');
  });

  testWidgets('mode immersion masque le chrome en lecture et revient au tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const TeleprompterScreen(
          title: 'Oser poser sa voix',
          author: 'Elokent',
          content: _sampleSpeech,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // En pause : titre, bandeau de ton actif et bouton Lecture visibles.
    expect(find.text('Oser poser sa voix'), findsOneWidget);
    expect(find.text('Ton : calme et posé'), findsWidgets);
    expect(find.text('Lecture'), findsOneWidget);

    // Démarre immédiatement (décompte désactivé par défaut).
    await tester.tap(find.text('Lecture'));
    await tester.pump(const Duration(milliseconds: 300));

    // En lecture : l'en-tête disparaît, la micro-pilule d'immersion apparaît.
    expect(find.text('Oser poser sa voix'), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);

    // Pause via la micro-pilule → retour des contrôles complets.
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(find.text('Oser poser sa voix'), findsOneWidget);
  });

  testWidgets('décompte optionnel 3·2·1 et réglage Miroir dans le volet Réglages', (
    tester,
  ) async {
    TeleprompterSettings? latest;
    await tester.pumpWidget(
      _wrap(
        TeleprompterScreen(
          title: 'Discours test',
          author: 'Auteur',
          content: _sampleSpeech,
          onSettingsChanged: (s) => latest = s,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Ouvre les réglages et active Décompte + Mode miroir.
    await tester.tap(find.byTooltip('Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('Réglages du prompteur'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Mode miroir'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Décompte 3 · 2 · 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mode miroir'));
    await tester.pumpAndSettle();

    expect(latest?.countdown, isTrue);
    expect(latest?.mirrorMode, isTrue);

    // Ferme les réglages puis lance la lecture → affiche le décompte « 3 ».
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lecture'));
    await tester.pump();
    expect(find.text('3'), findsOneWidget);

    // Toucher le décompte le passe et démarre la lecture immédiatement.
    await tester.tap(find.text('3'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('3'), findsNothing);
    expect(find.byTooltip('Pause'), findsOneWidget);

    // Met en pause avant la fin du test pour arrêter le Ticker proprement.
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('cycle des niveaux d’aide (Guidé → Épuré → Scène)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const TeleprompterScreen(
          title: 'Discours',
          author: 'Auteur',
          content: _sampleSpeech,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Guidé'), findsOneWidget);
    expect(find.text('Silence'), findsWidgets);

    // Passage en Épuré : plus de pastilles Silence, mais le ton reste affiché.
    await tester.tap(find.text('Guidé'));
    await tester.pumpAndSettle();
    expect(find.text('Épuré'), findsOneWidget);
    expect(find.text('Silence'), findsNothing);
    expect(find.text('Ton : calme et posé'), findsWidgets);

    // Passage en Scène : texte nu, plus de note de ton.
    await tester.tap(find.text('Épuré'));
    await tester.pumpAndSettle();
    expect(find.text('Scène'), findsOneWidget);
    expect(find.text('Ton : calme et posé'), findsNothing);
  });

  testWidgets('refus micro ne bloque pas la lecture', (tester) async {
    await tester.pumpWidget(
      _wrap(
        TeleprompterScreen(
          title: 'Discours',
          author: 'Auteur',
          content: _sampleSpeech,
          recorderFactory: () => _FakeSpeechRecorder(grantPermission: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('S’enregistrer'));
    await tester.pumpAndSettle();
    expect(
      find.text('Micro refusé : tu peux lire normalement sans enregistrement.'),
      findsOneWidget,
    );

    // La lecture reste entièrement fonctionnelle.
    await tester.tap(find.text('Lecture'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byTooltip('Pause'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
  });

  testWidgets('enregistrement micro armé et sauvegardé au débrief de fin', (
    tester,
  ) async {
    final fakeRecorder = _FakeSpeechRecorder(grantPermission: true);
    Uint8List? savedWav;
    int? finishedSec;
    int? rated;

    await tester.pumpWidget(
      _wrap(
        TeleprompterScreen(
          title: 'Court discours',
          author: 'Elokent',
          content: '> [Ton : posé]\n\nUn mot après l’autre.',
          recorderFactory: () => fakeRecorder,
          onRecordingSaved: (wav) async => savedWav = wav,
          onFinished: (s) => finishedSec = s,
          onRatingSelected: (r) => rated = r,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Arme le micro
    await tester.tap(find.byTooltip('S’enregistrer'));
    await tester.pumpAndSettle();
    expect(find.text('REC'), findsOneWidget);

    // Lance la lecture sur un texte très court → fin rapide et ouverture du Débrief.
    await tester.tap(find.text('Lecture'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(fakeRecorder.started, isTrue);
    expect(finishedSec, isNotNull);
    expect(savedWav, isNotNull);
    expect(find.text('Belle lecture !'), findsOneWidget);

    // Auto-évaluation bienveillante
    await tester.tap(find.text('À l’aise'));
    await tester.pumpAndSettle();
    expect(rated, 3);
  });

  testWidgets('changer le MPM modifie nettement la vitesse réelle de défilement', (
    tester,
  ) async {
    final longSpeech = List.filled(
      12,
      'Chaque phrase claire et posée donne à tes idées le temps de résonner dans la salle.',
    ).join('\n\n');

    Future<double> measureDistance(int wpm) async {
      await tester.pumpWidget(
        _wrap(
          TeleprompterScreen(
            key: ValueKey('wpm-$wpm'),
            title: 'Test vitesse',
            author: 'Elokent',
            content: longSpeech,
            initialWpm: wpm,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lecture'));
      await tester.pump();
      // Simule 1 seconde de défilement en frames de 50 ms
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final listView = tester.widget<ListView>(find.byType(ListView));
      final offset = listView.controller!.offset;
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      return offset;
    }

    final slowOffset = await measureDistance(80);
    final fastOffset = await measureDistance(200);

    expect(slowOffset, greaterThan(5));
    expect(fastOffset, greaterThan(slowOffset * 2.2));
  });
}
