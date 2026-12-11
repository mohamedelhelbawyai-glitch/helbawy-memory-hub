import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../handlers/database/app_database.dart';
import '../../domain/entities/skill.dart';
import '../../domain/entities/skill_draft.dart';
import '../models/skill_row_model.dart';

/// No visible, or no deleted, skill has the requested ID.
final class MissingSkill implements Exception {
  const MissingSkill();
}

/// SQLite persistence for skills, their tags and their certificate links.
class SkillLocalDatasource {
  const SkillLocalDatasource(this._database);

  static const _visible = 'deleted_at IS NULL';
  static const _listOrder = 'updated_at DESC, id DESC';

  final AppDatabase _database;

  Future<List<Skill>> readVisible({int? id}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final rows = await txn.query(
        'skills',
        where: id == null ? _visible : '$_visible AND id = ?',
        whereArgs: [?id],
        orderBy: _listOrder,
      );
      final tags = await _readTags(txn, [
        for (final row in rows) row['id']! as int,
      ]);
      return [
        for (final row in rows)
          SkillRowModel.skillOf(row, tags: tags[row['id']] ?? const []),
      ];
    });
  }

  /// Every stored link of the skill, whether or not its certificate is
  /// deleted.
  Future<Set<int>> readLinkedCertificateIds(int skillId) async {
    final db = await _database.open();
    final rows = await db.query(
      'skill_certificates',
      columns: const ['certificate_id'],
      where: 'skill_id = ?',
      whereArgs: [skillId],
    );
    return {for (final row in rows) row['certificate_id']! as int};
  }

  Future<int> countVisible() async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM skills WHERE $_visible',
    );
    return rows.single.values.single! as int;
  }

  Future<int> insert(SkillDraft draft, {required DateTime now}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final id = await txn.insert(
        'skills',
        SkillRowModel.newRowOf(draft, now.millisecondsSinceEpoch),
      );
      await _insertTags(txn, id, draft.tags);
      await _insertLinks(txn, id, draft.linkedCertificateIds);
      return id;
    });
  }

  /// Links in [unlinked] are removed; links absent from both [unlinked] and
  /// the draft stay, so hidden links survive the save.
  Future<void> update(
    int id,
    SkillDraft draft, {
    required Set<int> unlinked,
    required DateTime now,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final changed = await txn.update(
        'skills',
        SkillRowModel.rowOf(draft, now.millisecondsSinceEpoch),
        where: '$_visible AND id = ?',
        whereArgs: [id],
      );
      if (changed == 0) throw const MissingSkill();
      await txn.delete('skill_tags', where: 'skill_id = ?', whereArgs: [id]);
      await _insertTags(txn, id, draft.tags);
      if (unlinked.isNotEmpty) {
        await txn.delete(
          'skill_certificates',
          where:
              'skill_id = ? AND certificate_id IN '
              '(${_placeholders(unlinked.length)})',
          whereArgs: [id, ...unlinked],
        );
      }
      await _insertLinks(txn, id, draft.linkedCertificateIds);
    });
  }

  Future<void> setFavorite(int id, {required bool isFavorite}) => _updateOne(
    {'is_favorite': isFavorite ? 1 : 0},
    where: '$_visible AND id = ?',
    id: id,
  );

  Future<void> markDeleted(int id, {required DateTime now}) => _updateOne(
    {'deleted_at': now.millisecondsSinceEpoch},
    where: '$_visible AND id = ?',
    id: id,
  );

  Future<void> unmarkDeleted(int id) => _updateOne(
    {'deleted_at': null},
    where: 'deleted_at IS NOT NULL AND id = ?',
    id: id,
  );

  Future<void> _updateOne(
    Map<String, Object?> values, {
    required String where,
    required int id,
  }) async {
    final db = await _database.open();
    final changed = await db.update(
      'skills',
      values,
      where: where,
      whereArgs: [id],
    );
    if (changed == 0) throw const MissingSkill();
  }

  Future<Map<Object?, List<String>>> _readTags(
    DatabaseExecutor db,
    List<int> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final rows = await db.query(
      'skill_tags',
      where: 'skill_id IN (${_placeholders(ids.length)})',
      whereArgs: ids,
      orderBy: 'skill_id, position',
    );
    final tags = <Object?, List<String>>{};
    for (final row in rows) {
      (tags[row['skill_id']] ??= []).add(row['label']! as String);
    }
    return tags;
  }

  Future<void> _insertTags(
    DatabaseExecutor db,
    int id,
    List<String> tags,
  ) async {
    for (final (position, label) in tags.indexed) {
      await db.insert('skill_tags', {
        'skill_id': id,
        'position': position,
        'label': label,
      });
    }
  }

  Future<void> _insertLinks(
    DatabaseExecutor db,
    int id,
    Set<int> certificateIds,
  ) async {
    for (final certificateId in certificateIds) {
      await db.insert('skill_certificates', {
        'skill_id': id,
        'certificate_id': certificateId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  String _placeholders(int count) => List.filled(count, '?').join(', ');
}
