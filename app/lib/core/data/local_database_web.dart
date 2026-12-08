import 'dart:async';
import 'dart:js_interop';

import 'package:sqlite3/wasm.dart';
import 'package:web/web.dart' as web;

import 'local_database.dart';

Future<LocalDatabase> openDatabase(String? location) {
  final name = location ?? 'elokent';
  final opened = Completer<LocalDatabase>();
  final released = Completer<void>();
  late final Future<JSAny?> lockDone;

  Future<void> releaseLock() async {
    released.complete();
    await lockDone;
  }

  Future<JSAny?> holdLock(web.Lock? lock) async {
    if (lock == null) {
      opened.completeError(const LocalDatabaseInUse());
      return null;
    }
    try {
      opened.complete(await _openDatabase(name, releaseLock));
      await released.future;
    } catch (error, stack) {
      if (!opened.isCompleted) opened.completeError(error, stack);
    }
    return null;
  }

  // The SQLite VFS caches the database in this tab. Holding the browser lock
  // prevents a second tab from opening a stale copy and overwriting changes.
  final lock = web.window.navigator.locks.request(
    'elokent.sqlite.$name',
    web.LockOptions(ifAvailable: true),
    ((web.Lock? lock) => holdLock(lock).toJS).toJS,
  );

  lockDone = lock.toDart;
  unawaited(
    lockDone.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {
        if (!opened.isCompleted) opened.completeError(error, stack);
      },
    ),
  );
  return opened.future;
}

Future<LocalDatabase> _openDatabase(
  String name,
  Future<void> Function() releaseLock,
) async {
  final sqlite = await WasmSqlite3.loadFromUrl(
    Uri.base.resolve('sqlite3.wasm'),
  );
  final files = await IndexedDbFileSystem.open(dbName: name);
  try {
    sqlite.registerVirtualFileSystem(files, makeDefault: true);
    return SqliteDatabase(
      sqlite.open('/elokent.db'),
      flush: files.flush,
      closeFileSystem: () async {
        try {
          await files.close();
        } finally {
          await releaseLock();
        }
      },
    );
  } catch (_) {
    await files.close();
    rethrow;
  }
}
