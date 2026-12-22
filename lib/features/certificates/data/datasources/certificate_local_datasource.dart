import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../handlers/database/app_database.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_draft.dart';
import '../../domain/entities/certificate_file.dart';
import '../models/certificate_row_model.dart';

/// No visible, or no deleted, certificate has the id that was asked for.
final class MissingCertificate implements Exception {
  const MissingCertificate();
}

/// The certificate tables.
class CertificateLocalDatasource {
  const CertificateLocalDatasource(this._database);

  static const _visible = 'deleted_at IS NULL';
  static const _listOrder = 'issue_date DESC, created_at DESC, id DESC';

  final AppDatabase _database;

  /// Visible certificates in list order, or only the one with [id].
  Future<List<Certificate>> readVisible({int? id}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final rows = await txn.query(
        'certificates',
        where: id == null ? _visible : '$_visible AND id = ?',
        whereArgs: [?id],
        orderBy: _listOrder,
      );
      final tags = await _readTags(txn, id);
      final files = await _readFiles(txn, id);
      return [
        for (final row in rows)
          CertificateRowModel.certificateOf(
            row,
            tags: tags[row['id']] ?? const [],
            file: files[row['id']],
          ),
      ];
    });
  }

  Future<int> countVisible() async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM certificates WHERE $_visible',
    );
    return rows.single.values.single! as int;
  }

  /// Marks a file to be removed at the next start unless it is unlisted first.
  Future<void> listForCleanup(String relativePath) async =>
      _listForCleanup(await _database.open(), relativePath);

  Future<void> unlistFromCleanup(String relativePath) async =>
      _unlist(await _database.open(), relativePath);

  /// Writes a certificate and claims its [file] from the cleanup list, in one
  /// transaction.
  Future<int> insert(
    CertificateDraft draft,
    CertificateFile? file, {
    required DateTime now,
  }) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final id = await txn.insert(
        'certificates',
        CertificateRowModel.newRowOf(draft, now.millisecondsSinceEpoch),
      );
      await _insertTags(txn, id, draft.tags);
      if (file != null) await _insertFile(txn, id, file);
      return id;
    });
  }

  /// Writes the values of a visible certificate, keeping its file.
  Future<void> update(
    int id,
    CertificateDraft draft, {
    required DateTime now,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) => _writeValues(txn, id, draft, now));
  }

  /// Like [update], and puts [file] (or none) in place of the stored one. The
  /// replaced file is listed for removal; its path is returned.
  Future<String?> updateReplacingFile(
    int id,
    CertificateDraft draft,
    CertificateFile? file, {
    required DateTime now,
  }) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      await _writeValues(txn, id, draft, now);
      final replaced = (await _readFiles(txn, id))[id]?.relativePath;
      if (replaced != null) {
        await txn.delete(
          'certificate_files',
          where: 'certificate_id = ?',
          whereArgs: [id],
        );
        await _listForCleanup(txn, replaced);
      }
      if (file != null) await _insertFile(txn, id, file);
      return replaced;
    });
  }

  /// Never changes updatedAt (A7).
  Future<void> setFavorite(int id, {required bool isFavorite}) async =>
      _changeOne(
        await _database.open(),
        {'is_favorite': isFavorite ? 1 : 0},
        where: '$_visible AND id = ?',
        id: id,
      );

  Future<void> markDeleted(int id, {required DateTime now}) async => _changeOne(
    await _database.open(),
    {'deleted_at': now.millisecondsSinceEpoch},
    where: '$_visible AND id = ?',
    id: id,
  );

  Future<void> unmarkDeleted(int id) async => _changeOne(
    await _database.open(),
    {'deleted_at': null},
    where: 'deleted_at IS NOT NULL AND id = ?',
    id: id,
  );

  Future<void> _writeValues(
    DatabaseExecutor db,
    int id,
    CertificateDraft draft,
    DateTime now,
  ) async {
    await _changeOne(
      db,
      CertificateRowModel.rowOf(draft, now.millisecondsSinceEpoch),
      where: '$_visible AND id = ?',
      id: id,
    );
    await db.delete(
      'certificate_tags',
      where: 'certificate_id = ?',
      whereArgs: [id],
    );
    await _insertTags(db, id, draft.tags);
  }

  Future<void> _changeOne(
    DatabaseExecutor db,
    Map<String, Object?> values, {
    required String where,
    required int id,
  }) async {
    final changed = await db.update(
      'certificates',
      values,
      where: where,
      whereArgs: [id],
    );
    if (changed == 0) throw const MissingCertificate();
  }

  Future<void> _insertTags(
    DatabaseExecutor db,
    int id,
    List<String> tags,
  ) async {
    for (final (position, label) in tags.indexed) {
      await db.insert('certificate_tags', {
        'certificate_id': id,
        'position': position,
        'label': label,
      });
    }
  }

  /// Also claims the file from the cleanup list.
  Future<void> _insertFile(
    DatabaseExecutor db,
    int id,
    CertificateFile file,
  ) async {
    await db.insert(
      'certificate_files',
      CertificateRowModel.fileRowOf(id, file),
    );
    await _unlist(db, file.relativePath);
  }

  Future<Map<Object?, List<String>>> _readTags(
    DatabaseExecutor db,
    int? id,
  ) async {
    final rows = await db.query(
      'certificate_tags',
      where: id == null ? null : 'certificate_id = ?',
      whereArgs: id == null ? null : [id],
      orderBy: 'certificate_id, position',
    );
    final tags = <Object?, List<String>>{};
    for (final row in rows) {
      (tags[row['certificate_id']] ??= []).add(row['label']! as String);
    }
    return tags;
  }

  Future<Map<Object?, CertificateFile>> _readFiles(
    DatabaseExecutor db,
    int? id,
  ) async {
    final rows = await db.query(
      'certificate_files',
      where: id == null ? null : 'certificate_id = ?',
      whereArgs: id == null ? null : [id],
    );
    return {
      for (final row in rows)
        row['certificate_id']: CertificateRowModel.fileOf(row),
    };
  }

  Future<void> _listForCleanup(DatabaseExecutor db, String path) => db.insert(
    'file_cleanup',
    {'relative_path': path},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );

  Future<void> _unlist(DatabaseExecutor db, String path) =>
      db.delete('file_cleanup', where: 'relative_path = ?', whereArgs: [path]);
}
