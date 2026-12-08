import 'package:sqlite3/common.dart';

class LocalDatabaseInUse implements Exception {
  const LocalDatabaseInUse();
}

abstract interface class LocalDatabase {
  Future<void> execute(String sql, [List<Object?> args = const []]);
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> args = const [],
  ]);
  Future<void> close();
}

class SqliteDatabase implements LocalDatabase {
  SqliteDatabase(this.database, {this.flush, this.closeFileSystem});

  final CommonDatabase database;
  final Future<void> Function()? flush;
  final Future<void> Function()? closeFileSystem;

  @override
  Future<void> execute(String sql, [List<Object?> args = const []]) async {
    database.execute(sql, args);
    await flush?.call();
  }

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> args = const [],
  ]) async => database.select(sql, args).map(Map<String, Object?>.of).toList();

  @override
  Future<void> close() async {
    try {
      database.dispose();
    } finally {
      await closeFileSystem?.call();
    }
  }
}
