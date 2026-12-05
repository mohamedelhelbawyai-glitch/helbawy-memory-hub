import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../file_store_handler.dart';
import 'app_schema.dart';

export 'app_schema.dart' show Migration;

/// The on-device database of the owner's permanent records.
///
/// There is no destructive fallback: whatever cannot be opened stays on disk and
/// the caller gets the error. Only [delete] removes it.
class AppDatabase {
  AppDatabase(
    this._files, {
    List<Migration>? migrations,
    DatabaseFactory? factory,
  }) : _migrations = migrations ?? appMigrations,
       _factory = factory ?? databaseFactoryFfi;

  static const _databasePath = 'db/my_hub.db';
  static const _journalSuffixes = ['', '-journal', '-wal', '-shm'];

  /// Present once a database has existed, and carried by backups.
  static const _sidecarPath = 'db.initialized';

  final FileStore _files;
  final List<Migration> _migrations;
  final DatabaseFactory _factory;
  Future<Database>? _opening;

  /// Opens once. A failure is not remembered, so the next call tries again.
  Future<Database> open() =>
      _opening ??= _open().onError<Object>((error, stack) {
        _opening = null;
        Error.throwWithStackTrace(error, stack);
      });

  Future<void> close() async {
    final opening = _opening;
    _opening = null;
    if (opening == null) return;
    final Database database;
    try {
      database = await opening;
    } on Object {
      return; // It never opened, and whoever asked for it was told.
    }
    await database.close();
  }

  /// Removes the database without reading it, so a damaged one can go too.
  Future<void> delete() async {
    await close();
    await _files.delete(_sidecarPath);
    for (final suffix in _journalSuffixes) {
      await _files.delete('$_databasePath$suffix');
    }
  }

  Future<Database> _open() async {
    final file = await _files.file(_databasePath);
    final sidecar = await _files.file(_sidecarPath);
    final hasExisted = await sidecar.exists();
    if (hasExisted && await _isMissingOrEmpty(file)) {
      throw StateError('The database is lost');
    }
    await file.parent.create(recursive: true);
    final database = await _factory.openDatabase(
      p.normalize(file.absolute.path),
      options: OpenDatabaseOptions(
        version: _migrations.length,
        singleInstance: false,
        onConfigure: _configure,
        onCreate: _create,
        onUpgrade: (db, from, to) => _migrate(db, from),
        onDowngrade: (db, from, to) =>
            throw StateError('The database is from a newer version'),
      ),
    );
    if (!hasExisted) await sidecar.create(recursive: true);
    return database;
  }

  Future<bool> _isMissingOrEmpty(File file) async =>
      !await file.exists() || await file.length() == 0;

  Future<void> _configure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
    await db.execute('PRAGMA temp_store = MEMORY');
  }

  /// A new database must never stand in for records that were lost.
  Future<void> _create(Database db, int version) async {
    final sidecar = await _files.file(_sidecarPath);
    if (await sidecar.exists() || await _files.hasAttachments()) {
      throw StateError('Refusing to replace a lost database');
    }
    await _migrate(db, 0);
  }

  Future<void> _migrate(Database db, int from) async {
    for (final migration in _migrations.skip(from)) {
      await migration(db);
    }
  }
}
