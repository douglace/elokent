import 'dart:convert';

import '../domain/models.dart';
import 'local_database.dart';
import 'local_database_native.dart'
    if (dart.library.js_interop) 'local_database_web.dart'
    as platform;

class LocalStore {
  LocalStore({this.location});

  final String? location;
  Future<LocalDatabase>? _connection;

  Future<LocalDatabase> _database() => _connection ??= _open();

  Future<void> open() async {
    await _database();
  }

  Future<LocalDatabase> _open() async {
    try {
      final database = await platform.openDatabase(location);
      try {
        final version =
            (await database.select(
                  'PRAGMA user_version',
                )).single['user_version']
                as int;
        if (version > 1) {
          throw StateError('Unsupported database version: $version');
        }
        if (version == 0) {
          for (final table in [
            'preferences',
            'sessions',
            'speeches',
            'favorites',
            'drafts',
          ]) {
            await database.execute(
              'CREATE TABLE IF NOT EXISTS $table (id TEXT NOT NULL PRIMARY KEY, payload TEXT NOT NULL)',
            );
          }
          await database.execute('PRAGMA user_version = 1');
        }
        return database;
      } catch (_) {
        await database.close();
        rethrow;
      }
    } catch (_) {
      _connection = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final connection = _connection;
    if (connection == null) return;
    _connection = null;
    await (await connection).close();
  }

  Future<Map<String, dynamic>?> _load(String table, String id) async {
    final rows = await (await _database()).select(
      'SELECT payload FROM $table WHERE id = ?',
      [id],
    );
    return rows.isEmpty ? null : _decode(rows.single);
  }

  Map<String, dynamic> _decode(Map<String, Object?> row) =>
      jsonDecode(row['payload'] as String) as Map<String, dynamic>;

  Future<List<T>> _list<T>(
    String table,
    T Function(Map<String, dynamic>) decode,
  ) async {
    final rows = await (await _database()).select(
      'SELECT payload FROM $table ORDER BY id',
    );
    return rows.map((row) => decode(_decode(row))).toList();
  }

  Future<void> _save(
    String table,
    String id,
    Map<String, Object?> payload,
  ) async {
    await (await _database()).execute(
      'INSERT OR REPLACE INTO $table (id, payload) VALUES (?, ?)',
      [id, jsonEncode(payload)],
    );
  }

  Future<void> _delete(String table, String id) async {
    await (await _database()).execute('DELETE FROM $table WHERE id = ?', [id]);
  }

  Future<Preferences?> loadPreferences() async {
    final json = await _load('preferences', 'profile');
    return json == null ? null : Preferences.fromJson(json);
  }

  Future<void> savePreferences(Preferences value) async {
    if (!Preferences.dailyOptions.contains(value.dailyMinutes)) {
      throw ArgumentError.value(value.dailyMinutes, 'dailyMinutes');
    }
    await _save('preferences', 'profile', value.toJson());
  }

  /// Efface l'activité (séances, favoris) et remet les préférences par
  /// défaut. L'onboarding n'est pas rejoué.
  Future<void> clearUserData() async {
    final database = await _database();
    await database.execute('DELETE FROM sessions');
    await database.execute('DELETE FROM favorites');
    await savePreferences(const Preferences());
  }

  Future<void> saveSession(PracticeSession value) =>
      _save('sessions', value.id, value.toJson());
  Future<List<PracticeSession>> listSessions() =>
      _list('sessions', PracticeSession.fromJson);
  Future<void> deleteSession(String id) => _delete('sessions', id);

  Future<void> saveSpeech(UserSpeech speech) =>
      _save('speeches', speech.id, speech.toJson());
  Future<List<UserSpeech>> listSpeeches() =>
      _list('speeches', UserSpeech.fromJson);
  Future<void> deleteSpeech(String id) => _delete('speeches', id);

  Future<void> saveDraft(UserSpeech speech) =>
      _save('drafts', speech.id, speech.toJson());
  Future<List<UserSpeech>> listDrafts() => _list('drafts', UserSpeech.fromJson);
  Future<void> deleteDraft(String id) => _delete('drafts', id);

  Future<void> addFavorite(String id) => _save('favorites', id, {'id': id});
  Future<List<String>> listFavorites() =>
      _list('favorites', (json) => json['id'] as String);
  Future<void> removeFavorite(String id) => _delete('favorites', id);
}
