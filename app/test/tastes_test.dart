import 'dart:convert';

import 'package:elokent/core/domain/models.dart';
import 'package:elokent/features/speeches/data/catalog_providers.dart';
import 'package:elokent/features/speeches/domain/catalog.dart';
import 'package:elokent/features/teleprompter/presentation/speech_prep_screen.dart';
import 'package:elokent/features/teleprompter/presentation/teleprompter_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/memory_store.dart';

void main() {
  late Catalog catalog;
  setUpAll(() async => catalog = await loadCatalog(DiskBundle()));

  test('le discours mis en avant suit les thèmes préférés', () {
    final list = catalog.speeches
        .where((s) => s.level == Level.beginner && s.language == 'fr')
        .toList();
    final first = featuredSpeech(list)!;
    expect(first, list.first);

    final theme = list
        .expand((s) => s.themes)
        .firstWhere((t) => !first.themes.contains(t));
    final preferred = featuredSpeech(list, preferred: [theme])!;
    expect(preferred.themes, contains(theme));
    expect(preferred, isNot(first));

    // Une fois lu, on passe au suivant sur ce thème, puis au reste.
    final next = featuredSpeech(
      list,
      preferred: [theme],
      read: {preferred.slug},
    )!;
    expect(next, isNot(preferred));
    final all = {for (final s in list) s.slug};
    expect(featuredSpeech(list, preferred: [theme], read: all), list.first);
    expect(featuredSpeech(const []), isNull);
  });

  test('les orateurs des thèmes préférés passent devant', () {
    final plain = catalog.oratorsIn(catalog.speeches);
    final ranked = catalog.oratorsIn(catalog.speeches, preferred: ['paix']);
    expect(ranked.toSet(), plain.toSet());
    expect(ranked.length, plain.length);

    bool speaksOfPeace(Orator orator) =>
        catalog.speechesOf(orator.slug).any((s) => s.themes.contains('paix'));
    final count = ranked.where(speaksOfPeace).length;
    expect(count, greaterThan(0));
    expect(ranked.take(count).every(speaksOfPeace), isTrue);
    expect(ranked.first, isNot(plain.first));
  });

  testWidgets('Moi : la VO ouvre le catalogue sur toutes les langues', (
    tester,
  ) async {
    final store = await launchApp(tester);
    await openTab(tester, 'Moi');
    await tapVisible(tester, find.text('Discours en anglais (VO)'));
    expect(store.preferences!.originalVersion, isTrue);

    await openTab(tester, 'Discours');
    expect(find.text('100 discours'), findsOneWidget);
  });

  testWidgets('Moi : exporter copie les préférences en JSON', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await launchApp(tester);
    await openTab(tester, 'Moi');
    await tapVisible(tester, find.text('Exporter mes préférences'));

    expect(
      find.text('Préférences copiées dans le presse-papiers'),
      findsOneWidget,
    );
    final json = jsonDecode(copied!) as Map<String, dynamic>;
    expect(Preferences.fromJson(json).fontSize, 28);
    expect(json.keys, containsAll(['themes', 'originalVersion']));
  });

  testWidgets('Élo prépare la lecture, puis laisse la place au prompteur', (
    tester,
  ) async {
    await launchApp(tester);
    await tester.tap(find.bySemanticsLabel('Lire maintenant').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lire'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Préparation du discours…'), findsOneWidget);
    expect(find.byType(TeleprompterScreen), findsNothing);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.text('C’est à toi !'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.byType(SpeechPrepScreen), findsNothing);
    expect(find.byType(TeleprompterScreen), findsOneWidget);
  });

  testWidgets('un toucher passe la préparation', (tester) async {
    await launchApp(tester);
    await tester.tap(find.bySemanticsLabel('Lire maintenant').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lire'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Toucher pour passer'));
    await tester.pump();
    expect(find.byType(TeleprompterScreen), findsOneWidget);
  });

  testWidgets('animations réduites : préparation courte', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await launchApp(tester);
    await tester.tap(find.bySemanticsLabel('Lire maintenant').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lire'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(SpeechPrepScreen), findsOneWidget);

    await tester.pump(SpeechPrepScreen.reducedDuration);
    await tester.pump();
    expect(find.byType(TeleprompterScreen), findsOneWidget);
  });
}
