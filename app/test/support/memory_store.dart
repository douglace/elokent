import 'dart:io';

import 'package:elokent/core/data/local_providers.dart';
import 'package:elokent/core/data/local_store.dart';
import 'package:elokent/core/domain/models.dart';
import 'package:elokent/core/domain/voice_take.dart';
import 'package:elokent/features/diction/data/diction_providers.dart';
import 'package:elokent/features/pedagogy/data/pedagogy_providers.dart';
import 'package:elokent/features/speeches/data/catalog_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Stockage en mémoire pour les tests de widgets.
class MemoryStore extends LocalStore {
  MemoryStore({this.preferences});

  Preferences? preferences;
  @override
  Future<List<VoiceTake>> listTakes() async => [];
  final sessions = <String, PracticeSession>{};
  final favorites = <String>{};
  final userSpeeches = <String, UserSpeech>{};
  final drafts = <String, UserSpeech>{};

  @override
  Future<Preferences?> loadPreferences() async => preferences;

  @override
  Future<void> savePreferences(Preferences value) async => preferences = value;

  @override
  Future<void> saveSession(PracticeSession value) async =>
      sessions[value.id] = value;

  @override
  Future<List<PracticeSession>> listSessions() async =>
      sessions.values.toList();

  @override
  Future<void> clearUserData() async {
    sessions.clear();
    favorites.clear();
    userSpeeches.clear();
    drafts.clear();
    preferences = const Preferences();
  }

  @override
  Future<void> saveSpeech(UserSpeech speech) async =>
      userSpeeches[speech.id] = speech;

  @override
  Future<List<UserSpeech>> listSpeeches() async => userSpeeches.values.toList();

  @override
  Future<void> deleteSpeech(String id) async => userSpeeches.remove(id);

  @override
  Future<void> saveDraft(UserSpeech speech) async => drafts[speech.id] = speech;

  @override
  Future<List<UserSpeech>> listDrafts() async => drafts.values.toList();

  @override
  Future<void> deleteDraft(String id) async => drafts.remove(id);

  @override
  Future<void> addFavorite(String id) async => favorites.add(id);

  @override
  Future<void> removeFavorite(String id) async => favorites.remove(id);

  @override
  Future<List<String>> listFavorites() async => favorites.toList();
}

/// Lit les fichiers embarqués directement sur le disque : dans un test de
/// widget, `rootBundle` ne rend jamais les gros fichiers (horloge simulée).
class DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

/// Substitutions communes : stockage en mémoire et catalogue préchargé.
Future<List<Override>> testOverrides(LocalStore store) async {
  final bundle = DiskBundle();
  final catalog = await loadCatalog(bundle);
  final twisters = await loadTongueTwisters(bundle);
  final tips = await loadTips(bundle);
  final quotes = await loadQuotes(bundle);
  final exercises = await loadExercises(bundle);
  return [
    localStoreProvider.overrideWithValue(store),
    catalogProvider.overrideWith((_) => catalog),
    tongueTwistersProvider.overrideWith((_) => twisters),
    tipsProvider.overrideWith((_) => tips),
    quotesProvider.overrideWith((_) => quotes),
    exercisesProvider.overrideWith((_) => exercises),
  ];
}
