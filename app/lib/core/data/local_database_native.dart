import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as mobile;
import 'package:sqlite3/sqlite3.dart';

import 'local_database.dart';

Future<LocalDatabase> openDatabase(String? location) async {
  if (location == null) {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    location = '${directory.path}${Platform.pathSeparator}elokent.db';
  }
  if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
    return _MobileDatabase(
      await mobile.openDatabase(location, singleInstance: false),
    );
  }
  return SqliteDatabase(sqlite3.open(location));
}

class _MobileDatabase implements LocalDatabase {
  _MobileDatabase(this.database);

  final mobile.Database database;

  @override
  Future<void> execute(String sql, [List<Object?> args = const []]) =>
      database.execute(sql, args);

  @override
  Future<List<Map<String, Object?>>> select(
    String sql, [
    List<Object?> args = const [],
  ]) => database.rawQuery(sql, args);

  @override
  Future<void> close() => database.close();
}
