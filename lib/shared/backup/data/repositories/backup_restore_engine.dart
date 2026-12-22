import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../handlers/database/app_database.dart';
import '../../../../handlers/file_store_handler.dart';
import '../../../entry_catalog/domain/entities/entry_type.dart';
import '../../../local_data/data/repositories/startup_cleanup.dart';
import '../../../local_data/domain/data_changes.dart';
import '../../domain/entities/backup_summary.dart';
import '../../domain/entities/restore_mode.dart';
import 'backup_manifest.dart';
import 'staged_backup.dart';

/// Puts a staged backup on the device in one step: attachments are moved into
/// place first, then every row is written in one transaction. Any failure
/// removes the moved files and rolls the transaction back, so the device keeps
/// exactly what it had (D22).
class BackupRestoreEngine {
  BackupRestoreEngine(
    this._database,
    this._files,
    this._cleanup,
    this._changes,
  );

  final AppDatabase _database;
  final FileStore _files;
  final StartupCleanup _cleanup;
  final DataChanges _changes;

  /// The startup cleanup must already have run, because it clears `staging/`:
  /// opening a backup does that before it stages anything.
  Future<BackupSummary> apply(StagedBackup backup, RestoreMode mode) async {
    final db = await _database.open();
    final plan = await _planOf(db, backup, mode);
    final moved = <String>[];
    final newPaths = <String, String>{};
    try {
      for (final row in plan.fileRows) {
        final original = row['relative_path']! as String;
        final target = _files.newAttachmentPath(row['name']! as String);
        await _files.move(backup.stagedFiles[original]!, target);
        moved.add(target);
        newPaths[original] = target;
      }
      await db.transaction((txn) async {
        if (mode is ReplaceAll) await _eraseAll(txn);
        await _insert(txn, plan, newPaths);
      });
    } catch (_) {
      await _removeMoved(moved);
      rethrow;
    }
    _changes.notify();
    if (mode is ReplaceAll) await _removeOldFiles();
    return BackupSummary(
      restored: {
        for (final type in EntryType.values) type: plan.inserted[type]!.length,
      },
      skipped: plan.skipped,
      attachments: moved.length,
    );
  }

  Future<_Plan> _planOf(
    Database db,
    StagedBackup backup,
    RestoreMode mode,
  ) async {
    final inserted = <EntryType, List<Map<String, Object?>>>{};
    final skipped = <EntryType, int>{};
    for (final type in EntryType.values) {
      final existing = mode is MergeEntries
          ? await _existingKeys(db, BackupManifest.tableOf(type))
          : const <String>{};
      final rows = BackupManifest.rows(
        backup.manifest,
        BackupManifest.tableOf(type),
      );
      inserted[type] = [
        for (final row in rows)
          if (!existing.contains(_keyOf(row))) row,
      ];
      skipped[type] = rows.length - inserted[type]!.length;
    }
    final certificateIds = {
      for (final row in inserted[EntryType.certificate]!) row['id'],
    };
    final fileRows = [
      for (final row in BackupManifest.rows(
        backup.manifest,
        BackupManifest.certificateFiles,
      ))
        if (certificateIds.contains(row['certificate_id'])) row,
    ];
    for (final row in fileRows) {
      if (!backup.stagedFiles.containsKey(row['relative_path'])) {
        throw FormatException('Missing file ${row['relative_path']}');
      }
    }
    return _Plan(
      manifest: backup.manifest,
      inserted: inserted,
      skipped: skipped,
      fileRows: fileRows,
    );
  }

  /// Entries are the same when type, title (ignoring case) and creation time
  /// are (D20). Deleted entries count too.
  Future<Set<String>> _existingKeys(Database db, String table) async => {
    for (final row in await db.query(table, columns: ['title', 'created_at']))
      _keyOf(row),
  };

  String _keyOf(Map<String, Object?> row) =>
      '${(row['title'] as String?)?.toLowerCase()}|${row['created_at']}';

  Future<void> _eraseAll(Transaction txn) async {
    await txn.rawInsert(
      'INSERT OR REPLACE INTO file_cleanup (relative_path) '
      'SELECT relative_path FROM certificate_files',
    );
    await txn.delete('note_drafts');
    for (final table in [
      BackupManifest.certificates,
      BackupManifest.notes,
      BackupManifest.goals,
    ]) {
      await txn.delete(table);
    }
  }

  Future<void> _insert(
    Transaction txn,
    _Plan plan,
    Map<String, String> newPaths,
  ) async {
    await _insertEntries(
      txn,
      plan,
      type: EntryType.certificate,
      columns: BackupManifest.certificateColumns,
      children: {
        BackupManifest.certificateTags: (
          parentColumn: 'certificate_id',
          columns: const ['position', 'label'],
        ),
      },
      files: newPaths,
    );
    await _insertEntries(
      txn,
      plan,
      type: EntryType.note,
      columns: BackupManifest.noteColumns,
      children: {
        BackupManifest.noteTags: (
          parentColumn: 'note_id',
          columns: const ['position', 'label'],
        ),
      },
    );
    await _insertEntries(
      txn,
      plan,
      type: EntryType.goal,
      columns: BackupManifest.goalColumns,
      children: {
        BackupManifest.goalMilestones: (
          parentColumn: 'goal_id',
          columns: const ['position', 'title', 'is_done'],
        ),
        BackupManifest.goalTags: (
          parentColumn: 'goal_id',
          columns: const ['position', 'label'],
        ),
      },
    );
  }

  Future<void> _insertEntries(
    Transaction txn,
    _Plan plan, {
    required EntryType type,
    required List<String> columns,
    required Map<String, ({String parentColumn, List<String> columns})>
    children,
    Map<String, String>? files,
  }) async {
    final ids = <Object?, int>{};
    for (final row in plan.inserted[type]!) {
      ids[row['id']] = await txn.insert(
        BackupManifest.tableOf(type),
        _pick(row, columns),
      );
    }
    for (final MapEntry(key: table, value: child) in children.entries) {
      for (final row in BackupManifest.rows(plan.manifest, table)) {
        final parent = ids[row[child.parentColumn]];
        if (parent == null) continue;
        await txn.insert(table, {
          child.parentColumn: parent,
          ..._pick(row, child.columns),
        });
      }
    }
    if (files == null) return;
    for (final row in plan.fileRows) {
      final parent = ids[row['certificate_id']];
      if (parent == null) continue;
      await txn.insert(BackupManifest.certificateFiles, {
        'certificate_id': parent,
        'relative_path': files[row['relative_path']],
        ..._pick(row, const ['name', 'kind', 'size_bytes']),
      });
    }
  }

  /// Only the listed columns, and only plain values.
  Map<String, Object?> _pick(Map<String, Object?> row, List<String> columns) =>
      {
        for (final column in columns)
          if (row.containsKey(column)) column: _plain(row[column]),
      };

  Object? _plain(Object? value) {
    if (value == null || value is int || value is String) return value;
    throw FormatException('Unexpected value $value');
  }

  Future<void> _removeMoved(List<String> moved) async {
    for (final path in moved) {
      try {
        await _files.delete(path);
      } on Exception {
        // The file is unlisted clutter; the next start clears staging only, so
        // this is the best that can be done.
      }
    }
  }

  /// The old attachments were listed for removal in the transaction.
  Future<void> _removeOldFiles() async {
    try {
      await _cleanup.removeListedFiles();
    } on Exception {
      // Left for the next start.
    }
  }
}

final class _Plan {
  const _Plan({
    required this.manifest,
    required this.inserted,
    required this.skipped,
    required this.fileRows,
  });

  final Map<String, Object?> manifest;
  final Map<EntryType, List<Map<String, Object?>>> inserted;
  final Map<EntryType, int> skipped;
  final List<Map<String, Object?>> fileRows;
}
