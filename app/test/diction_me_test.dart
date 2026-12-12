import 'package:elokent/core/domain/models.dart';
import 'package:elokent/features/diction/data/diction_providers.dart';
import 'package:elokent/features/diction/domain/tongue_twister.dart';
import 'package:elokent/features/teleprompter/presentation/teleprompter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/memory_store.dart';

void main() {
  test('les segments se regroupent par mot', () {
    final twister = TongueTwister(
      slug: 's',
      level: Level.beginner,
      text: "Les chaussettes de l'archiduchesse sont-elles sèches ?",
      segments: const [
        'Les', 'chau', 'ssettes', 'de', "l'ar", 'chi', 'du', 'chesse',
        'sont-elles', 'sè', 'ches ?', //
      ],
      focus: 'S / CH',
      tip: '',
    );
    expect(twister.words, [
      [0],
      [1, 2],
      [3],
      [4, 5, 6, 7],
      [8],
      [9, 10],
    ]);
  });

  test('les 24 phrases embarquées : 6 par niveau, découpage fidèle', () async {
    final twisters = await loadTongueTwisters(DiskBundle());
    for (final level in Level.values) {
      expect(twisters.where((t) => t.level == level).length, 6);
    }
    for (final twister in twisters) {
      expect(
        twister.segments.join().replaceAll(' ', ''),
        twister.text.replaceAll(' ', ''),
        reason: twister.slug,
      );
      expect(
        twister.words.expand((word) => word).length,
        twister.segments.length,
        reason: twister.slug,
      );
      expect(
        twister.words.length,
        twister.text.split(' ').where((w) => RegExp(r'\w').hasMatch(w)).length,
        reason: twister.slug,
      );
    }
  });

  testWidgets('lecture guidée menée au bout : phrase travaillée', (
    tester,
  ) async {
    final store = await launchApp(tester);
    await openTab(tester, 'Diction');
    expect(find.textContaining('0 / 6 phrases travaillées'), findsOneWidget);

    await tapVisible(tester, find.text('Ton thé t\'a-t-il ôté ta toux ?'));
    expect(find.text('Son T'), findsOneWidget);

    await tester.tap(find.text('Lancer le rythme'));
    await tester.pump();
    expect(find.text('Arrêter'), findsOneWidget);
    expect(store.sessions, isEmpty);

    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Lancer le rythme'), findsOneWidget);
    expect(find.text('Travaillée'), findsOneWidget);
    expect(store.sessions.values.single.kind, SessionKind.exercise);

    await tester.tap(find.text('Suivante'));
    await tester.pumpAndSettle();
    expect(find.textContaining(' / 6'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 / 6 phrases travaillées'), findsOneWidget);
  });

  testWidgets('arrêter le rythme en route ne marque rien', (tester) async {
    final store = await launchApp(tester);
    await openTab(tester, 'Diction');
    await tapVisible(tester, find.text('Ton thé t\'a-t-il ôté ta toux ?'));

    await tester.tap(find.text('Lancer le rythme'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.text('Arrêter'));
    await tester.pump(const Duration(seconds: 6));
    expect(store.sessions, isEmpty);
  });

  testWidgets('Moi : favoris, réglages du prompteur et thème', (tester) async {
    final store = await launchApp(tester, favorites: {'oser-poser-sa-voix'});
    await openTab(tester, 'Moi');

    expect(find.text('Favoris · 1'), findsOneWidget);
    expect(find.text('Oser poser sa voix'), findsOneWidget);
    await tester.tap(find.text('Lus · 0'));
    await tester.pumpAndSettle();
    expect(find.text('Rien de lu pour l\'instant'), findsOneWidget);

    await tapVisible(tester, find.bySemanticsLabel('Très grande'));
    await tapVisible(tester, find.byType(Switch).first);
    expect(store.preferences!.fontSize, 34);
    expect(store.preferences!.showMarks, isFalse);

    await tapVisible(tester, find.text('Sombre'));
    expect(store.preferences!.theme, AppTheme.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    // Changer un réglage ne renvoie pas vers l'accueil.
    expect(find.text('Apparence'), findsOneWidget);

    await openTab(tester, 'Discours');
    await tester.tap(find.bySemanticsLabel('Lire maintenant').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lire'));
    await tester.pumpAndSettle();
    final teleprompter = tester.widget<TeleprompterScreen>(
      find.byType(TeleprompterScreen),
    );
    expect(teleprompter.initialFontSize, 34);
    expect(teleprompter.initialShowMarkers, isFalse);
  });

  testWidgets('Moi : changer de niveau, puis tout effacer', (tester) async {
    final store = await launchApp(tester, favorites: {'oser-poser-sa-voix'});
    await openTab(tester, 'Moi');

    await tapVisible(tester, find.bySemanticsLabel(RegExp('^Expert')));
    expect(store.preferences!.initialLevel, Level.expert);

    await tapVisible(tester, find.text('Effacer mes données'));
    expect(find.text('Effacer tes données ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(store.favorites, hasLength(1));

    await tapVisible(tester, find.text('Effacer mes données'));
    await tester.tap(find.text('Effacer'));
    await tester.pumpAndSettle();
    expect(store.favorites, isEmpty);
    expect(store.preferences!.initialLevel, Level.beginner);
    expect(find.text('Données effacées'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text('Favoris · 0'), findsOneWidget);
  });
}
