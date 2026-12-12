import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import 'local_store.dart';

final localStoreProvider = Provider<LocalStore>((ref) => LocalStore());

final preferencesProvider = FutureProvider<Preferences?>((ref) {
  return ref.watch(localStoreProvider).loadPreferences();
});

/// Toutes les séances enregistrées (discours lus, phrases travaillées).
final sessionsProvider = FutureProvider<List<PracticeSession>>((ref) {
  return ref.watch(localStoreProvider).listSessions();
});

/// Enregistre les préférences puis les fait relire par toute l'app.
Future<void> updatePreferences(WidgetRef ref, Preferences value) async {
  await ref.read(localStoreProvider).savePreferences(value);
  ref.invalidate(preferencesProvider);
}

final takesProvider = FutureProvider(
  (ref) => ref.watch(localStoreProvider).listTakes(),
);
