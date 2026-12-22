import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../handlers/database/app_database.dart';
import '../../../entry_catalog/domain/entities/entry_ref.dart';
import '../../../entry_catalog/domain/entities/entry_type.dart';
import '../../domain/entities/deleted_entry.dart';

/// No stored entry is deleted under that reference.
final class MissingDeletedEntry implements Exception {
  const MissingDeletedEntry(this.ref);

  final EntryRef ref;

  @override
  String toString() => 'No deleted ${ref.type.name} with id ${ref.id}';
}

/// The SQL behind Recently Deleted: reading, restoring and erasing.
class DeletedEntryStore {
  DeletedEntryStore(this._database);

  final AppDatabase _database;

  Future<List<DeletedEntry>> list() async {
    final db = await _database.open();
    final entries = <DeletedEntry>[];
    for (final type in EntryType.values) {
      final rows = await db.query(
        _tableOf(type),
        columns: ['id', 'title', 'deleted_at'],
        where: 'deleted_at IS NOT NULL',
      );
      for (final row in rows) {
        entries.add(
          DeletedEntry(
            ref: EntryRef(type, row['id']! as int),
            title: row['title']! as String,
            deletedAt: DateTime.fromMillisecondsSinceEpoch(
              row['deleted_at']! as int,
            ),
          ),
        );
      }
    }
    return entries..sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
  }

  Future<void> restore(EntryRef ref) async {
    final db = await _database.open();
    final changed = await db.update(
      _tableOf(ref.type),
      {'deleted_at': null},
      where: 'deleted_at IS NOT NULL AND id = ?',
      whereArgs: [ref.id],
    );
    if (changed == 0) throw MissingDeletedEntry(ref);
  }

  /// Erases the entry; its tags, milestones and file rows go with it, and its
  /// file is listed for removal.
  Future<void> deletePermanently(EntryRef ref) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      await _listFiles(txn, ref.type, 'id = ?', [ref.id]);
      final erased = await txn.delete(
        _tableOf(ref.type),
        where: 'deleted_at IS NOT NULL AND id = ?',
        whereArgs: [ref.id],
      );
      if (erased == 0) throw MissingDeletedEntry(ref);
    });
  }

  /// Erases every entry deleted at or before [cutoff]; completes with how many.
  Future<int> purgeOlderThan(DateTime cutoff) async {
    final db = await _database.open();
    final limit = cutoff.millisecondsSinceEpoch;
    return db.transaction((txn) async {
      var erased = 0;
      for (final type in EntryType.values) {
        await _listFiles(
          txn,
          type,
          'deleted_at IS NOT NULL AND deleted_at <= ?',
          [limit],
        );
        erased += await txn.delete(
          _tableOf(type),
          where: 'deleted_at IS NOT NULL AND deleted_at <= ?',
          whereArgs: [limit],
        );
      }
      return erased;
    });
  }

  /// Only certificates have files.
  Future<void> _listFiles(
    DatabaseExecutor txn,
    EntryType type,
    String where,
    List<Object?> args,
  ) async {
    if (type != EntryType.certificate) return;
    await txn.rawInsert(
      'INSERT OR REPLACE INTO file_cleanup (relative_path) '
      'SELECT relative_path FROM certificate_files WHERE certificate_id IN '
      '(SELECT id FROM certificates WHERE $where)',
      args,
    );
  }

  String _tableOf(EntryType type) => switch (type) {
    EntryType.certificate => 'certificates',
    EntryType.note => 'notes',
    EntryType.goal => 'goals',
  };
}
