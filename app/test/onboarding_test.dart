import 'package:elokent/app.dart';
import 'package:elokent/core/data/local_store.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:elokent/core/router/app_router.dart';
import 'package:elokent/features/speeches/data/catalog_providers.dart';
import 'package:elokent/features/speeches/domain/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/memory_store.dart';

Future<void> launch(WidgetTester tester, LocalStore store) async {
  if (tester.view.physicalSize.width > 400) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }
  final overrides = (await tester.runAsync(() => testOverrides(store)))!;
  await tester.pumpWidget(
    ProviderScope(overrides: overrides, child: const ElokentApp()),
  );
  await tester.pumpAndSettle();
}

Future<void> tapLabel(WidgetTester tester, String label) =>
    tapVisible(tester, find.text(label));

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ElokentApp)));

String location(WidgetTester tester) => containerOf(
  tester,
).read(appRouterProvider).routeInformationProvider.value.uri.path;

void main() {
  testWidgets('premier lancement : bienvenue, sans compte', (tester) async {
    await launch(tester, MemoryStore());

    expect(find.text('BIENVENUE SUR ELOKENT'), findsOneWidget);
    expect(find.text('Vrais discours'), findsOneWidget);
    expect(find.text('Passer'), findsOneWidget);
    expect(find.bySemanticsLabel('Étape 1 sur 3'), findsOneWidget);
  });

  testWidgets('parcours complet : niveau, thèmes et VO enregistrés', (
    tester,
  ) async {
    final store = MemoryStore();
    await launch(tester, store);

    await tapLabel(tester, 'Commencer');
    // Sans niveau choisi, on ne peut pas continuer.
    await tapLabel(tester, 'Continuer');
    expect(find.text('Lis une phrase à voix haute.'), findsOneWidget);

    await tapLabel(tester, 'Avancé');
    await tapLabel(tester, 'Continuer');
    expect(find.text('C’est parti'), findsOneWidget);

    await tapLabel(tester, 'Paix');
    await tapLabel(tester, 'Courage');
    expect(find.text('C’est parti · 2 thèmes'), findsOneWidget);
    await tapLabel(tester, 'Courage');
    expect(find.text('C’est parti · 1 thème'), findsOneWidget);
    await tapLabel(tester, 'Discours en anglais (VO)');
    expect(store.preferences, isNull);

    await tapLabel(tester, 'C’est parti · 1 thème');
    expect(location(tester), '/speeches');
    expect(store.preferences!.initialLevel, Level.advanced);
    expect(store.preferences!.themes, ['paix']);
    expect(store.preferences!.originalVersion, isTrue);
    // La VO activée ouvre le catalogue sur toutes les langues.
    expect(
      containerOf(tester).read(speechFiltersProvider).language,
      SpeechLanguage.all,
    );
  });

  testWidgets('Passer garde le niveau choisi et ignore le reste', (
    tester,
  ) async {
    final store = MemoryStore();
    await launch(tester, store);

    await tapLabel(tester, 'Commencer');
    await tapLabel(tester, 'Expert');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Justice');
    await tapLabel(tester, 'Passer');

    expect(location(tester), '/speeches');
    expect(store.preferences!.initialLevel, Level.expert);
    expect(store.preferences!.themes, isEmpty);
    expect(store.preferences!.originalVersion, isFalse);
    expect(
      containerOf(tester).read(speechFiltersProvider).language,
      SpeechLanguage.fr,
    );
  });

  testWidgets('Passer dès la bienvenue : niveau débutant', (tester) async {
    final store = MemoryStore();
    await launch(tester, store);
    await tapLabel(tester, 'Passer');
    expect(store.preferences!.initialLevel, Level.beginner);
  });

  testWidgets('Retour conserve les choix', (tester) async {
    await launch(tester, MemoryStore());

    await tapLabel(tester, 'Commencer');
    await tapLabel(tester, 'Intermédiaire');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Liberté');

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Étape 2 sur 3'), findsOneWidget);
    // Le retour système recule aussi d'une étape.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('BIENVENUE SUR ELOKENT'), findsOneWidget);
    expect(find.byTooltip('Retour'), findsNothing);

    await tapLabel(tester, 'Commencer');
    await tapLabel(tester, 'Continuer');
    expect(find.text('C’est parti · 1 thème'), findsOneWidget);
  });

  testWidgets('écran étroit, grand texte et animations réduites', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final store = MemoryStore();
    await launch(tester, store);
    expect(tester.takeException(), isNull);

    await tapLabel(tester, 'Commencer');
    await tapLabel(tester, 'Débutant');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Science et progrès');
    await tapLabel(tester, 'C’est parti · 1 thème');

    expect(tester.takeException(), isNull);
    expect(store.preferences!.themes, ['science et progrès']);
  });

  test('préférences enregistrées avant le lot 3 : relues sans thèmes', () {
    final legacy = const Preferences().toJson()
      ..remove('themes')
      ..remove('originalVersion');
    final preferences = Preferences.fromJson(legacy);
    expect(preferences.themes, isEmpty);
    expect(preferences.originalVersion, isFalse);
  });
}
