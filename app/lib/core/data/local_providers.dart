import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import 'local_store.dart';

final localStoreProvider = Provider<LocalStore>((ref) => LocalStore());

final preferencesProvider = FutureProvider<Preferences?>((ref) {
  return ref.watch(localStoreProvider).loadPreferences();
});
