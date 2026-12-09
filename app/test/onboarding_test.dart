import 'package:elokent/app.dart';
import 'package:elokent/core/data/local_providers.dart';
import 'package:elokent/core/data/local_store.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:elokent/core/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryPreferencesStore extends LocalStore {
  Preferences? preferences;

  @override
  Future<Preferences?> loadPreferences() async => preferences;

  @override
  Future<void> savePreferences(Preferences value) async {
    preferences = value;
  }
}

Future<void> launch(WidgetTester tester, LocalStore store) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [localStoreProvider.overrideWithValue(store)],
      child: const ElokentApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapLabel(WidgetTester tester, String label) async {
  final control = find.text(label);
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('firstLaunchOffline', (tester) async {
    await launch(tester, MemoryPreferencesStore());

    expect(find.text('Qu’aimerais-tu améliorer ?'), findsOneWidget);
    expect(find.text('Aucun compte requis.'), findsOneWidget);
    expect(find.byTooltip('Activer le thème sombre'), findsOneWidget);
  });

  testWidgets('onboardingSkipAccount', (tester) async {
    final store = MemoryPreferencesStore();
    await launch(tester, store);

    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Voir mon plan');
    expect(find.text('Ton plan est prêt !'), findsOneWidget);
    expect(store.preferences, isNull);
    await tapLabel(tester, 'Commencer mon entraînement');

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ElokentApp)),
    );
    expect(
      container.read(appRouterProvider).routeInformationProvider.value.uri.path,
      '/today',
    );
    expect(store.preferences?.dailyMinutes, 5);
    expect(store.preferences?.initialLevel, Level.beginner);
    expect(store.preferences?.goal, PracticeGoal.general);
    expect(store.preferences?.theme, AppTheme.light);
  });

  testWidgets('back and theme switch preserve choices before saving', (
    tester,
  ) async {
    final store = MemoryPreferencesStore();
    await launch(tester, store);

    await tapLabel(tester, 'Améliorer ma diction');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Intermédiaire');
    await tester.tap(find.byTooltip('Activer le thème sombre'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Étape précédente'));
    await tester.pumpAndSettle();
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, '15 min');
    await tapLabel(tester, 'Voir mon plan');

    expect(find.text('Améliorer ma diction'), findsOneWidget);
    expect(find.text('Intermédiaire'), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
    await tapLabel(tester, 'Commencer mon entraînement');

    expect(store.preferences?.goal, PracticeGoal.diction);
    expect(store.preferences?.initialLevel, Level.intermediate);
    expect(store.preferences?.dailyMinutes, 15);
    expect(store.preferences?.theme, AppTheme.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('tap-to-edit on ready screen jumps back to chosen step', (
    tester,
  ) async {
    final store = MemoryPreferencesStore();
    await launch(tester, store);

    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Voir mon plan');
    expect(find.text('Ton plan est prêt !'), findsOneWidget);
    expect(find.text('Ta première séance'), findsOneWidget);

    await tapLabel(tester, 'Mieux m’exprimer');
    expect(find.text('Qu’aimerais-tu améliorer ?'), findsOneWidget);
    await tapLabel(tester, 'Gagner en confiance');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, 'Continuer');
    await tapLabel(tester, '10 min');
    await tapLabel(tester, 'Voir mon plan');

    expect(find.text('Gagner en confiance'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    await tapLabel(tester, 'Commencer mon entraînement');

    expect(store.preferences?.goal, PracticeGoal.confidence);
    expect(store.preferences?.dailyMinutes, 10);
  });

  testWidgets('reduced motion and narrow mobile viewport complete cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);

    final store = MemoryPreferencesStore();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(375, 812),
          disableAnimations: true,
        ),
        child: ProviderScope(
          overrides: [localStoreProvider.overrideWithValue(store)],
          child: const ElokentApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Qu’aimerais-tu améliorer ?'), findsOneWidget);
    await tapLabel(tester, 'Préparer un discours');
    await tapLabel(tester, 'Continuer');
    expect(find.text('Tu pars d’où ?'), findsOneWidget);
    await tapLabel(tester, 'Continuer');
    expect(find.text('Conseillé'), findsOneWidget);
    await tapLabel(tester, 'Voir mon plan');
    expect(find.text('Ton plan est prêt !'), findsOneWidget);
    await tapLabel(tester, 'Commencer mon entraînement');

    expect(store.preferences?.goal, PracticeGoal.speech);
    expect(tester.takeException(), isNull);
  });
}
