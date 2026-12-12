import 'dart:convert';
import 'dart:typed_data';

import '../domain/models.dart';
import '../domain/voice_take.dart';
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
        if (version > 2) {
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
        }
        if (version < 2) {
          await database.execute('''CREATE TABLE IF NOT EXISTS voice_takes (
            id INTEGER PRIMARY KEY AUTOINCREMENT, slug TEXT NOT NULL,
            captured INTEGER NOT NULL, wav BLOB NOT NULL,
            first_take INTEGER NOT NULL, latest INTEGER NOT NULL DEFAULT 1,
            best INTEGER NOT NULL DEFAULT 0)''');
          // Rotation atomique : une prise intermédiaire ne survit que si elle est étoilée.
          await database.execute('''CREATE TRIGGER IF NOT EXISTS rotate_takes
            AFTER INSERT ON voice_takes BEGIN
              DELETE FROM voice_takes WHERE slug = NEW.slug AND id != NEW.id
                AND first_take = 0 AND best = 0;
              UPDATE voice_takes SET latest = 0 WHERE slug = NEW.slug AND id != NEW.id;
            END''');
          await database.execute('PRAGMA user_version = 2');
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
    await database.execute('DELETE FROM voice_takes');
    await database.execute('DELETE FROM sessions');
    await database.execute('DELETE FROM favorites');
    await savePreferences(const Preferences());
  }

  Future<List<VoiceTake>> listTakes() async {
    final rows = await (await _database()).select(
      '''
      SELECT id,slug,captured,first_take,latest,best FROM voice_takes ORDER BY id DESC''',
    );
    return rows.map(VoiceTake.fromRow).toList();
  }

  Future<void> addTake(String slug, Uint8List wav) async {
    await (await _database()).execute(
      '''
      INSERT INTO voice_takes(slug,captured,wav,first_take)
      VALUES(?,?,?,NOT EXISTS(SELECT 1 FROM voice_takes WHERE slug=?))''',
      [slug, DateTime.now().millisecondsSinceEpoch, wav, slug],
    );
  }

  Future<Uint8List> readTake(int id) async {
    final db = await _database();
    // Rester sous la taille de fenêtre du curseur Android.
    const chunk = 512 * 1024;
    final audio = BytesBuilder(copy: false);
    while (true) {
      final row = (await db.select(
        'SELECT substr(wav,?,?) AS part FROM voice_takes WHERE id=?',
        [audio.length + 1, chunk, id],
      )).single;
      final bytes = row['part'] as Uint8List;
      audio.add(bytes);
      if (bytes.length < chunk) return audio.takeBytes();
    }
  }

  Future<void> chooseBest(VoiceTake take) async {
    final db = await _database();
    await db.execute('UPDATE voice_takes SET best=(id=?) WHERE slug=?', [
      take.id,
      take.slug,
    ]);
    await db.execute(
      'DELETE FROM voice_takes WHERE slug=? AND first_take=0 AND latest=0 AND best=0',
      [take.slug],
    );
  }

  Future<void> deleteTake(int id) async {
    await (await _database()).execute('DELETE FROM voice_takes WHERE id=?', [
      id,
    ]);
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
