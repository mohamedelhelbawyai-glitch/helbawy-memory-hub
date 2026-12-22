import 'dart:io';

import '../../../../handlers/database/app_database.dart';
import '../../../../core/clock.dart';
import '../../../../handlers/file_store_handler.dart';
import '../../../recycle_bin/data/repositories/deleted_entry_store.dart';
import '../../../recycle_bin/domain/entities/deleted_entry.dart';

/// Removes what an earlier process left behind. Repositories await it before
/// their first read or write.
class StartupCleanup {
  StartupCleanup(
    this._files,
    this._database, {
    this._deletedEntries,
    Clock? clock,
  }) : _now = clock ?? DateTime.now;

  final FileStore _files;
  final AppDatabase _database;
  final DeletedEntryStore? _deletedEntries;
  final Clock _now;
  Future<void>? _leftovers;
  Future<void>? _run;

  /// Staged files and picker copies: no form of this process owns them yet.
  /// A failure is not remembered, so the next call tries again.
  Future<void> clearLeftovers() =>
      _leftovers ??= _clearLeftovers().onError<Object>((error, stack) {
        _leftovers = null;
        Error.throwWithStackTrace(error, stack);
      });

  /// [clearLeftovers], then the files the database lists for removal. A database
  /// that cannot be opened is reported and tried again on the next call.
  Future<void> run() => _run ??= _runAll().onError<Object>((error, stack) {
    _run = null;
    Error.throwWithStackTrace(error, stack);
  });

  void reset() {
    _leftovers = null;
    _run = null;
  }

  Future<void> _runAll() async {
    await clearLeftovers();
    await _purgeExpiredEntries();
    await _removeListedFiles();
  }

  Future<void> _clearLeftovers() async {
    await _bestEffort(_files.clearStaging);
    await _bestEffort(_files.clearTransient);
  }

  /// Removes the files the database lists for removal.
  Future<void> removeListedFiles() => _removeListedFiles();

  /// Entries deleted 30 days ago or more are erased at the first start of the
  /// process (HB-02.4). A failure is left for the next start: it must not stop
  /// the owner from reading their data.
  Future<void> _purgeExpiredEntries() async {
    final deletedEntries = _deletedEntries;
    if (deletedEntries == null) return;
    try {
      await deletedEntries.purgeOlderThan(
        _now().subtract(DeletedEntry.retention),
      );
    } on Exception {
      // Tried again next start.
    }
  }

  Future<void> _removeListedFiles() async {
    final db = await _database.open();
    for (final row in await db.query('file_cleanup')) {
      final path = row['relative_path']! as String;
      await _bestEffort(() async {
        await _files.delete(path);
        await db.delete(
          'file_cleanup',
          where: 'relative_path = ?',
          whereArgs: [path],
        );
      });
    }
  }

  /// What cannot be removed now is only clutter, and is tried again next start.
  Future<void> _bestEffort(Future<void> Function() removal) async {
    try {
      await removal();
    } on FileSystemException {
      // Left for the next start.
    }
  }
}
