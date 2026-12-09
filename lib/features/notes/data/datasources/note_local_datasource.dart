import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../handlers/database/app_database.dart';
import '../../domain/entities/note.dart';
import '../../domain/entities/note_draft.dart';
import '../models/note_draft_row_model.dart';
import '../models/note_row_model.dart';

/// No visible, or no deleted, note has the requested ID.
final class MissingNote implements Exception {
  const MissingNote();
}

/// SQLite persistence for notes, tags, and drafts.
class NoteLocalDatasource {
  const NoteLocalDatasource(this._database);

  static const _visible = 'deleted_at IS NULL';
  static const _listOrder = 'updated_at DESC, created_at DESC, id DESC';

  final AppDatabase _database;

  Future<List<Note>> readVisible({int? id}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final rows = await txn.query(
        'notes',
        where: id == null ? _visible : '$_visible AND id = ?',
        whereArgs: [?id],
        orderBy: _listOrder,
      );
      final tags = await _readTags(txn, id);
      return [
        for (final row in rows)
          NoteRowModel.noteOf(row, tags: tags[row['id']] ?? const []),
      ];
    });
  }

  Future<int> countVisible() async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM notes WHERE $_visible',
    );
    return rows.single.values.single! as int;
  }

  Future<int> insert(NoteDraft draft, {required DateTime now}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final id = await txn.insert(
        'notes',
        NoteRowModel.newRowOf(draft, now.millisecondsSinceEpoch),
      );
      await _insertTags(txn, id, draft.tags);
      await txn.delete(
        'note_drafts',
        where: 'draft_key = ?',
        whereArgs: const [NoteDraft.newDraftKey],
      );
      return id;
    });
  }

  Future<void> update(int id, NoteDraft draft, {required DateTime now}) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final changed = await txn.update(
        'notes',
        NoteRowModel.rowOf(draft, now.millisecondsSinceEpoch),
        where: '$_visible AND id = ?',
        whereArgs: [id],
      );
      if (changed == 0) throw const MissingNote();
      await txn.delete('note_tags', where: 'note_id = ?', whereArgs: [id]);
      await _insertTags(txn, id, draft.tags);
      await txn.delete(
        'note_drafts',
        where: 'draft_key = ?',
        whereArgs: [NoteDraft.editDraftKey(id)],
      );
    });
  }

  Future<void> setFavorite(int id, {required bool isFavorite}) async {
    final db = await _database.open();
    final changed = await db.update(
      'notes',
      {'is_favorite': isFavorite ? 1 : 0},
      where: '$_visible AND id = ?',
      whereArgs: [id],
    );
    if (changed == 0) throw const MissingNote();
  }

  Future<void> markDeleted(List<int> ids, {required DateTime now}) async {
    final uniqueIds = ids.toSet().toList();
    if (uniqueIds.isEmpty) return;
    final placeholders = _placeholders(uniqueIds.length);
    final db = await _database.open();
    await db.transaction((txn) async {
      final changed = await txn.update(
        'notes',
        {'deleted_at': now.millisecondsSinceEpoch},
        where: '$_visible AND id IN ($placeholders)',
        whereArgs: uniqueIds,
      );
      if (changed != uniqueIds.length) throw const MissingNote();
      await txn.delete(
        'note_drafts',
        where: 'note_id IN ($placeholders)',
        whereArgs: uniqueIds,
      );
    });
  }

  Future<void> unmarkDeleted(List<int> ids) async {
    final uniqueIds = ids.toSet().toList();
    if (uniqueIds.isEmpty) return;
    final placeholders = _placeholders(uniqueIds.length);
    final db = await _database.open();
    await db.transaction((txn) async {
      final changed = await txn.update(
        'notes',
        {'deleted_at': null},
        where: 'deleted_at IS NOT NULL AND id IN ($placeholders)',
        whereArgs: uniqueIds,
      );
      if (changed != uniqueIds.length) throw const MissingNote();
    });
  }

  Future<NoteDraft?> readMostRecentDraft() async {
    final db = await _database.open();
    final rows = await db.rawQuery('''
SELECT d.*
FROM note_drafts d
LEFT JOIN notes n ON n.id = d.note_id
WHERE d.note_id IS NULL OR n.deleted_at IS NULL
ORDER BY d.updated_at DESC, (d.note_id IS NULL) DESC, d.draft_key DESC
LIMIT 1
''');
    if (rows.isEmpty) return null;
    return NoteDraftRowModel.draftOf(rows.single);
  }

  Future<NoteDraft?> readDraft(String draftKey) async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      '''
SELECT d.*
FROM note_drafts d
LEFT JOIN notes n ON n.id = d.note_id
WHERE d.draft_key = ? AND (d.note_id IS NULL OR n.deleted_at IS NULL)
LIMIT 1
''',
      [draftKey],
    );
    if (rows.isEmpty) return null;
    return NoteDraftRowModel.draftOf(rows.single);
  }

  Future<void> upsertDraft(NoteDraft draft, {required DateTime now}) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final noteId = draft.noteId;
      if (noteId != null) {
        final visible = await txn.query(
          'notes',
          columns: const ['id'],
          where: '$_visible AND id = ?',
          whereArgs: [noteId],
          limit: 1,
        );
        if (visible.isEmpty) throw const MissingNote();
      }
      await txn.insert(
        'note_drafts',
        NoteDraftRowModel.rowOf(draft, now.millisecondsSinceEpoch),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<void> deleteDraft(String draftKey) async {
    final db = await _database.open();
    await db.delete(
      'note_drafts',
      where: 'draft_key = ?',
      whereArgs: [draftKey],
    );
  }

  String _placeholders(int count) => List.filled(count, '?').join(', ');

  Future<void> _insertTags(
    DatabaseExecutor db,
    int id,
    List<String> tags,
  ) async {
    for (final (position, label) in tags.indexed) {
      await db.insert('note_tags', {
        'note_id': id,
        'position': position,
        'label': label,
      });
    }
  }

  Future<Map<Object?, List<String>>> _readTags(
    DatabaseExecutor db,
    int? id,
  ) async {
    final rows = await db.query(
      'note_tags',
      where: id == null ? null : 'note_id = ?',
      whereArgs: id == null ? null : [id],
      orderBy: 'note_id, position',
    );
    final tags = <Object?, List<String>>{};
    for (final row in rows) {
      (tags[row['note_id']] ??= []).add(row['label']! as String);
    }
    return tags;
  }
}
