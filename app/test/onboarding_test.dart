import 'package:elokent/app.dart';
import 'package:elokent/core/config/supabase_config.dart';
import 'package:elokent/core/data/local_providers.dart';
import 'package:elokent/core/data/local_store.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:elokent/core/router/app_router.dart';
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

void main() {
  testWidgets('firstLaunchOffline', (tester) async {
    expect(SupabaseConfig.isConfigured, isFalse);
    await launch(tester, MemoryPreferencesStore());

    expect(find.text('Bienvenue dans Elokent'), findsOneWidget);
    expect(find.text('Ton objectif quotidien'), findsOneWidget);
    expect(find.text('Continuer sans compte'), findsOneWidget);
  });

  testWidgets('onboardingSkipAccount', (tester) async {
    final store = MemoryPreferencesStore();
    await launch(tester, store);

    final button = find.text('Continuer sans compte');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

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
    expect(find.text('Bienvenue dans Elokent'), findsNothing);
  });
}
