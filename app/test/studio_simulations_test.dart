import 'package:elokent/core/domain/models.dart';
import 'package:elokent/features/pedagogy/data/pedagogy_providers.dart';
import 'package:elokent/features/practice/domain/simulations.dart';
import 'package:elokent/features/studio/domain/auto_annotator.dart';
import 'package:elokent/features/studio/domain/speech_templates.dart';
import 'package:elokent/features/teleprompter/domain/eloquence_markup_parser.dart';
import 'package:elokent/features/teleprompter/presentation/teleprompter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/memory_store.dart';

void main() {
  group('Studio & Contenus V2 — tests unitaires', () {
    test('autoAnnotateSpeech ajoute respire/pause/silence sans dupliquer', () {
      const raw =
          'Bonjour à toutes et à tous ; nous sommes réunis aujourd’hui pour parler d’un sujet essentiel.\n\n'
          'Pourquoi hésitons-nous toujours avant de prendre la parole ?\n\n'
          'Parce que nous oublions qu’une voix calme suffit déjà.';

      final annotated = autoAnnotateSpeech(raw);
      expect(annotated, contains('[respire]'));
      expect(annotated, contains('[pause]'));
      expect(annotated, contains('[silence]'));

      // Idempotent : une seconde passe ne duplique pas les balises.
      expect(autoAnnotateSpeech(annotated), annotated);

      // Suppression propre des balises inline.
      final stripped = stripInlineEloquenceMarks(annotated);
      expect(stripped, isNot(contains('[pause]')));
      expect(stripped, isNot(contains('[silence]')));
      expect(stripped, isNot(contains('[respire]')));
    });

    test('les 5 gabarits Studio et les 7 simulations sont complets', () {
      expect(curatedSpeechTemplates.length, 5);
      for (final template in curatedSpeechTemplates) {
        expect(
          EloquenceMarkupParser.countSpokenWords(template.content),
          greaterThan(30),
          reason: template.id,
        );
        expect(templateById(template.id), isNotNull);
      }

      expect(curatedSimulations.length, 7);
      for (final sim in curatedSimulations) {
        expect(sim.structureSteps.length, 3, reason: sim.id);
        expect(sim.surpriseObjection, isNotEmpty, reason: sim.id);
      }
    });

    test('le fonds éditorial enrichi (tips, quotes, exercises) se charge intégralement', () async {
      final bundle = DiskBundle();
      final tips = await loadTips(bundle);
      final quotes = await loadQuotes(bundle);
      final exercises = await loadExercises(bundle);

      expect(tips.length, 15);
      expect(quotes.length, 20);
      expect(exercises.where((e) => e.isBreathing).length, 3);
      expect(exercises.where((e) => e.isImprovisation).length, 12);
    });
  });

  group('Studio & Simulations — tests widgets', () {
    testWidgets('Studio : créer depuis un gabarit, auto-annoter et lancer au prompteur', (
      tester,
    ) async {
      final store = await launchApp(tester);

      await tapVisible(tester, find.text('Studio'));
      expect(find.text('Studio · Mes discours'), findsOneWidget);

      await tapVisible(tester, find.text('Partir d’un gabarit guidé'));
      await tapVisible(tester, find.textContaining('Pitch en 60 secondes'));

      expect(find.text('Nouveau discours'), findsOneWidget);
      await tester.tap(find.text('Aperçu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Écrire'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Répéter au prompteur'));
      await tester.pumpAndSettle();

      expect(store.userSpeeches.length, 1);
      expect(find.byType(TeleprompterScreen), findsOneWidget);
    });

    testWidgets('Simulations réelles : relance surprise et enregistrement de séance', (
      tester,
    ) async {
      final store = await launchApp(tester);
      await openTab(tester, 'Diction');

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(-250, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simuler'));
      await tester.pumpAndSettle();

      expect(find.text('Simulations réelles'), findsOneWidget);
      await tapVisible(tester, find.text('Démarrer la simulation'));

      await tapVisible(tester, find.text('Afficher la relance maintenant'));
      expect(find.text('RELANCE SURPRISE'), findsOneWidget);

      await tapVisible(tester, find.text('Terminer la simulation'));
      expect(find.textContaining('Simulation terminée'), findsOneWidget);
      expect(
        store.sessions.values.any(
          (s) =>
              s.sourceId == 'sim:entretien' &&
              s.skills.contains(Skill.presence),
        ),
        isTrue,
      );
    });
  });
}
