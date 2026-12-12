import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../domain/catalog.dart';

const _root = 'assets/content';

Future<Catalog> loadCatalog(AssetBundle bundle) async {
  Future<List<Map<String, dynamic>>> read(String path) async =>
      (jsonDecode(await bundle.loadString('$_root/$path')) as List)
          .cast<Map<String, dynamic>>();

  final files = await Future.wait([
    read('orators.json'),
    read('fr/speeches.json'),
    read('en/speeches.json'),
  ]);
  return Catalog(
    orators: files[0].map(Orator.fromJson).toList(),
    speeches: [...files[1], ...files[2]].map(Speech.fromJson).toList(),
  );
}

final catalogProvider = FutureProvider<Catalog>(
  (ref) => loadCatalog(rootBundle),
);

/// Filtres du catalogue. Ils repartent de la langue par défaut quand le
/// réglage « VO » change, et seulement à ce moment-là.
final speechFiltersProvider = StateProvider<SpeechFilters>((ref) {
  final originalVersion = ref.watch(
    preferencesProvider.select(
      (value) => value.valueOrNull?.originalVersion ?? false,
    ),
  );
  return SpeechFilters(
    language: originalVersion ? SpeechLanguage.all : SpeechLanguage.fr,
  );
});

/// Niveau affiché dans le catalogue ; nul tant que l'utilisateur n'a rien
/// choisi, auquel cas le niveau de ses préférences s'applique.
final selectedLevelProvider = StateProvider<Level?>((ref) => null);

/// Discours lus jusqu'au bout.
final readSlugsProvider = FutureProvider<Set<String>>((ref) async {
  final sessions = await ref.watch(sessionsProvider.future);
  return {
    for (final session in sessions)
      if (session.kind == SessionKind.lesson &&
          session.status == SessionStatus.completed)
        session.sourceId,
  };
});

final favoritesProvider = FutureProvider<Set<String>>((ref) async {
  return (await ref.watch(localStoreProvider).listFavorites()).toSet();
});

Future<void> toggleFavorite(WidgetRef ref, String slug) async {
  final store = ref.read(localStoreProvider);
  final favorites = ref.read(favoritesProvider).valueOrNull ?? const {};
  await (favorites.contains(slug)
      ? store.removeFavorite(slug)
      : store.addFavorite(slug));
  ref.invalidate(favoritesProvider);
}

Future<void> markSpeechRead(
  WidgetRef ref,
  Speech speech,
  int seconds, {
  int? rating,
}) async {
  final now = DateTime.now();
  await ref
      .read(localStoreProvider)
      .saveSession(
        PracticeSession(
          id: 'speech-${speech.slug}',
          kind: SessionKind.lesson,
          sourceId: speech.slug,
          status: SessionStatus.completed,
          startedAt: now.subtract(Duration(seconds: seconds)),
          completedAt: now,
          localDate: now.toIso8601String().substring(0, 10),
          activeSeconds: seconds,
          optionalRating: rating,
        ),
      );
  ref.invalidate(sessionsProvider);
}
