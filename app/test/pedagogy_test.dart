import 'dart:math' as math;
import 'dart:typed_data';

import 'package:elokent/core/domain/models.dart';
import 'package:elokent/features/diction/data/diction_providers.dart';
import 'package:elokent/features/pedagogy/data/pedagogy_providers.dart';
import 'package:elokent/features/pedagogy/domain/daily_coach.dart';
import 'package:elokent/features/pedagogy/domain/learning_paths.dart';
import 'package:elokent/features/pedagogy/domain/pedagogy_models.dart';
import 'package:elokent/features/speeches/data/catalog_providers.dart';
import 'package:elokent/features/speeches/domain/catalog.dart';
import 'package:elokent/features/teleprompter/data/speech_recorder.dart';
import 'package:elokent/features/teleprompter/domain/local_voice_analyzer.dart';
import 'package:elokent/features/teleprompter/presentation/teleprompter_screen.dart';
import 'package:elokent/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/memory_store.dart';

/// Construit un WAV PCM16 16 kHz mono composé de segments `(durationMs, amplitude)`.
Uint8List _buildSyntheticWav(List<(int ms, double amp)> segments) {
  const sampleRate = 16000;
  final totalSamples = segments.fold<int>(
    0,
    (sum, seg) => sum + (sampleRate * seg.$1 ~/ 1000),
  );
  final pcm = ByteData(totalSamples * 2);
  var sampleIndex = 0;
  for (final (ms, amp) in segments) {
    final count = sampleRate * ms ~/ 1000;
    for (var i = 0; i < count; i++) {
      final value = (amp * math.sin(2 * math.pi * 220 * i / sampleRate) * 32767)
          .round()
          .clamp(-32768, 32767);
      pcm.setInt16(sampleIndex * 2, value, Endian.little);
      sampleIndex++;
    }
  }
  return encodePcm16Wav(pcm.buffer.asUint8List(), sampleRate: sampleRate);
}

void main() {
  group('Lot 1 & 2 — Modèles pédagogiques, rhétorique et analyse vocale locale', () {
    test('tous les discours embarqués exposent focus_skills et au moins un Skill', () async {
      final bundle = DiskBundle();
      final catalog = await loadCatalog(bundle);
      final tips = await loadTips(bundle);
      final quotes = await loadQuotes(bundle);
      final exercises = await loadExercises(bundle);

      expect(tips.length, greaterThanOrEqualTo(5));
      expect(quotes.length, greaterThanOrEqualTo(8));
      expect(exercises.where((e) => e.isBreathing), isNotEmpty);
      expect(exercises.where((e) => e.isImprovisation), isNotEmpty);

      for (final speech in catalog.speeches) {
        expect(speech.focusSkills, isNotEmpty, reason: speech.slug);
        expect(speech.skills, isNotEmpty, reason: speech.slug);
        expect(tipForSpeech(speech, tips), isNotNull, reason: speech.slug);
      }

      // Filtre par compétence fonctionne.
      final rhythmSpeeches = catalog.filter(
        const SpeechFilters().toggleSkill(Skill.rhythm),
      );
      expect(rhythmSpeeches, isNotEmpty);
      expect(
        rhythmSpeeches.every((s) => s.skills.contains(Skill.rhythm)),
        isTrue,
      );
    });

    test('tous les mini-parcours guidés référencent des discours existants', () async {
      final catalog = await loadCatalog(DiskBundle());
      for (final path in curatedLearningPaths) {
        final resolved = path.resolveSpeeches(catalog);
        expect(resolved.length, path.speechSlugs.length, reason: path.id);
      }
    });

    test('analyzeSpeechRhetoric identifie Exorde, Péroraison et procédés', () async {
      final catalog = await loadCatalog(DiskBundle());
      final speech = catalog.speech('plaidoyer-pour-la-curiosite')!;
      final movements = analyzeSpeechRhetoric(speech);
      expect(movements.length, greaterThanOrEqualTo(3));
      expect(movements.first.label, contains('Exorde'));
      expect(movements.last.label, contains('Péroraison'));
      final allDevices = movements.expand((m) => m.devices).toSet();
      expect(allDevices, contains('Anaphore'));
    });

    test('LocalVoiceAnalyzer détecte les pauses et le relief vocal sur un WAV synthétique', () {
      // 1 s parole douce → 0,8 s silence → 1 s parole forte → 1,6 s silence → 1 s parole
      final wav = _buildSyntheticWav([
        (1000, 0.08),
        (800, 0.0),
        (1000, 0.45),
        (1600, 0.0),
        (1000, 0.12),
      ]);
      final obs = LocalVoiceAnalyzer.analyzeWav(wav, expectedCues: 2);
      expect(obs, isNotNull);
      expect(obs!.pauseCount, 2);
      expect(obs.longSilenceCount, 1);
      expect(obs.expectedCues, 2);
      expect(obs.speechRatio, greaterThan(0.4));
      expect(obs.speechRatio, lessThan(0.8));
      expect(obs.dynamicRangeDb, greaterThan(8.0));

      // Silence pur → null
      final silent = _buildSyntheticWav([(1500, 0.0)]);
      expect(LocalVoiceAnalyzer.analyzeWav(silent), isNull);
    });

    test('DailyCoach sélectionne la compétence la moins pratiquée', () async {
      final bundle = DiskBundle();
      final catalog = await loadCatalog(bundle);
      final twisters = await loadTongueTwisters(bundle);
      final tips = await loadTips(bundle);

      final planFresh = buildDailySessionPlan(
        catalog: catalog,
        twisters: twisters,
        tips: tips,
        sessions: const [],
        preferences: const Preferences(),
      );
      expect(planFresh, isNotNull);
      expect(planFresh!.targetSkill, Skill.rhythm);
      expect(planFresh.tip, isNotNull);

      // Après plusieurs séances de rythme, le coach pivote vers la voix.
      final now = DateTime.now();
      final planAfterRhythm = buildDailySessionPlan(
        catalog: catalog,
        twisters: twisters,
        tips: tips,
        sessions: [
          PracticeSession(
            id: 's1',
            kind: SessionKind.lesson,
            sourceId: 'oser-poser-sa-voix',
            status: SessionStatus.completed,
            startedAt: now,
            completedAt: now,
            activeSeconds: 60,
            skills: const [Skill.rhythm],
          ),
        ],
        preferences: const Preferences(),
      );
      expect(planAfterRhythm!.targetSkill, Skill.voice);
    });
  });

  group('Widgets pédagogiques (Lots 1 à 4)', () {
    testWidgets('Fiche discours : objectifs cliquables, conseil avant de lire et Décryptage', (
      tester,
    ) async {
      await launchApp(tester);
      await tester.tap(find.bySemanticsLabel('Lire maintenant').first);
      await tester.pumpAndSettle();

      expect(find.text('Ce que tu vas travailler'), findsOneWidget);
      expect(find.text('Le conseil avant de lire'), findsOneWidget);

      // Ouvre la fiche explicative d'une compétence.
      await tapVisible(tester, find.text('Débit posé'));
      expect(find.text('Comment le dire à voix haute'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Active le mode Décryptage rhétorique.
      await tapVisible(tester, find.text('Décryptage'));
      expect(find.text('Exorde · Accroche'), findsOneWidget);
      expect(find.text('Péroraison · Chute'), findsOneWidget);
    });

    testWidgets('Prompteur : mode Mots-clés (4e palier) et Boucle sur un paragraphe', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TeleprompterScreen(
            title: 'Discours test',
            author: 'Elokent',
            content:
                '> [Ton : calme]\n\nPremier paragraphe avec **emphase**.\n\nSecond paragraphe à **répéter**.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cycle complet jusqu'au 4e palier Mots-clés.
      await tester.tap(find.text('Guidé'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Épuré'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scène'));
      await tester.pumpAndSettle();
      expect(find.text('Mots-clés'), findsOneWidget);

      // Active puis désactive la boucle sur le paragraphe courant.
      await tester.tap(find.text('Boucle'));
      await tester.pumpAndSettle();
      expect(find.text('Boucle §1'), findsOneWidget);
      await tester.tap(find.text('Boucle §1'));
      await tester.pumpAndSettle();
      expect(find.text('Boucle'), findsOneWidget);
    });

    testWidgets('Ateliers actifs : Déclamer (2 intentions sans micro) enregistre la séance', (
      tester,
    ) async {
      final store = await launchApp(tester);
      await openTab(tester, 'Diction');

      expect(find.text('Souffle'), findsOneWidget);
      expect(find.text('Déclamer'), findsOneWidget);
      expect(find.text('Improviser'), findsOneWidget);

      await tester.tap(find.text('Déclamer'));
      await tester.pumpAndSettle();
      expect(find.text('DÉFI DES 2 INTENTIONS'), findsOneWidget);

      await tapVisible(
        tester,
        find.text('Je l’ai dite à voix haute → 2e intention'),
      );
      await tapVisible(
        tester,
        find.text('Je l’ai dite à voix haute → Terminer'),
      );
      expect(find.text('Deux intentions explorées !'), findsOneWidget);
      expect(
        store.sessions.values.any(
          (s) =>
              s.sourceId.startsWith('declaim:') &&
              s.skills.contains(Skill.voice),
        ),
        isTrue,
      );
    });

    testWidgets('Séance guidée 5 min et Mes 6 compétences dans Moi', (
      tester,
    ) async {
      await launchApp(tester);

      await tapVisible(tester, find.text('Séance guidée · 5 min'));
      expect(find.text('Ta séance du jour'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      await openTab(tester, 'Moi');
      await tester.scrollUntilVisible(
        find.text('Improvisation'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Mes 6 compétences'), findsOneWidget);
      expect(find.text('Rythme & silences'), findsOneWidget);
      expect(find.text('Improvisation'), findsOneWidget);
    });
  });
}
