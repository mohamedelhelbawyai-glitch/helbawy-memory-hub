import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../handlers/database/app_database.dart';
import '../../domain/entities/learning_stage.dart';
import '../../domain/entities/learning_stage_change.dart';
import '../../domain/entities/learning_topic.dart';
import '../../domain/entities/learning_topic_draft.dart';
import '../models/learning_topic_row_model.dart';

/// No visible, or no deleted, learning topic has the requested ID.
final class MissingLearningTopic implements Exception {
  const MissingLearningTopic();
}

/// SQLite persistence for learning topics, their resource links, and tags.
class LearningTopicLocalDatasource {
  const LearningTopicLocalDatasource(this._database);

  static const _visible = 'deleted_at IS NULL';
  static const _listOrder = 'updated_at DESC, id DESC';

  final AppDatabase _database;

  Future<List<LearningTopic>> readVisible({int? id}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final rows = await txn.query(
        'learning_topics',
        where: id == null ? _visible : '$_visible AND id = ?',
        whereArgs: [?id],
        orderBy: _listOrder,
      );
      final ids = [for (final row in rows) row['id']! as int];
      final links = await _readChildStrings(
        txn,
        table: 'learning_topic_links',
        column: 'url',
        ids: ids,
      );
      final tags = await _readChildStrings(
        txn,
        table: 'learning_topic_tags',
        column: 'label',
        ids: ids,
      );
      return [
        for (final row in rows)
          LearningTopicRowModel.topicOf(
            row,
            links: links[row['id']] ?? const [],
            tags: tags[row['id']] ?? const [],
          ),
      ];
    });
  }

  Future<int> countVisible() async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM learning_topics WHERE $_visible',
    );
    return rows.single.values.single! as int;
  }

  Future<int> insert(LearningTopicDraft draft, {required DateTime now}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final id = await txn.insert(
        'learning_topics',
        LearningTopicRowModel.newRowOf(draft, now.millisecondsSinceEpoch),
      );
      await _insertLinks(txn, id, draft.resolvedLinks);
      await _insertTags(txn, id, draft.tags);
      return id;
    });
  }

  Future<void> update(
    int id,
    LearningTopicDraft draft, {
    required DateTime now,
  }) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final current = await txn.query(
        'learning_topics',
        columns: const ['stage', 'stage_changed_at'],
        where: '$_visible AND id = ?',
        whereArgs: [id],
      );
      if (current.isEmpty) throw const MissingLearningTopic();

      final previousStage = LearningTopicRowModel.stageOf(
        current.single['stage']! as String,
      );
      final previousDate = switch (current.single['stage_changed_at']) {
        final int epochMs => DateTime.fromMillisecondsSinceEpoch(epochMs),
        _ => null,
      };
      final nextStageChangedAt = LearningStageChange.dateFor(
        newStage: draft.stage,
        previousStage: previousStage,
        previousDate: previousDate,
        now: now,
      );

      await txn.update(
        'learning_topics',
        LearningTopicRowModel.updateRowOf(
          draft,
          stageChangedAt: nextStageChangedAt?.millisecondsSinceEpoch,
          now: now.millisecondsSinceEpoch,
        ),
        where: '$_visible AND id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'learning_topic_links',
        where: 'topic_id = ?',
        whereArgs: [id],
      );
      await _insertLinks(txn, id, draft.resolvedLinks);
      await txn.delete(
        'learning_topic_tags',
        where: 'topic_id = ?',
        whereArgs: [id],
      );
      await _insertTags(txn, id, draft.tags);
    });
  }

  /// Returns `true` when the stage changed and was written, `false` when the
  /// topic was already in [stage] (no-op).
  Future<bool> updateStage(
    int id,
    LearningStage stage, {
    required DateTime now,
  }) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final current = await txn.query(
        'learning_topics',
        columns: const ['stage'],
        where: '$_visible AND id = ?',
        whereArgs: [id],
      );
      if (current.isEmpty) throw const MissingLearningTopic();
      final previous = LearningTopicRowModel.stageOf(
        current.single['stage']! as String,
      );
      if (previous == stage) return false;

      final timestamp = now.millisecondsSinceEpoch;
      await txn.update(
        'learning_topics',
        {
          'stage': LearningTopicRowModel.stageNames[stage],
          'stage_changed_at': timestamp,
          'updated_at': timestamp,
        },
        where: '$_visible AND id = ?',
        whereArgs: [id],
      );
      return true;
    });
  }

  Future<void> updateLearningNotes(
    int id,
    String? notes, {
    required DateTime now,
  }) => _updateOne(
    {
      'learning_notes': LearningTopicRowModel.optionalText(notes),
      'updated_at': now.millisecondsSinceEpoch,
    },
    where: '$_visible AND id = ?',
    id: id,
  );

  Future<void> setLinkedSkill(
    int id, {
    required int skillId,
    required DateTime now,
  }) => _updateOne(
    {'linked_skill_id': skillId, 'updated_at': now.millisecondsSinceEpoch},
    where: '$_visible AND id = ?',
    id: id,
  );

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
      'learning_topics',
      values,
      where: where,
      whereArgs: [id],
    );
    if (changed == 0) throw const MissingLearningTopic();
  }

  Future<Map<Object?, List<String>>> _readChildStrings(
    DatabaseExecutor db, {
    required String table,
    required String column,
    required List<int> ids,
  }) async {
    if (ids.isEmpty) return const {};
    final rows = await db.query(
      table,
      where: 'topic_id IN (${_placeholders(ids.length)})',
      whereArgs: ids,
      orderBy: 'topic_id, position',
    );
    final grouped = <Object?, List<String>>{};
    for (final row in rows) {
      (grouped[row['topic_id']] ??= []).add(row[column]! as String);
    }
    return grouped;
  }

  Future<void> _insertLinks(
    DatabaseExecutor db,
    int id,
    List<String> links,
  ) async {
    for (final (position, url) in links.indexed) {
      await db.insert('learning_topic_links', {
        'topic_id': id,
        'position': position,
        'url': url,
      });
    }
  }

  Future<void> _insertTags(
    DatabaseExecutor db,
    int id,
    List<String> tags,
  ) async {
    for (final (position, label) in tags.indexed) {
      await db.insert('learning_topic_tags', {
        'topic_id': id,
        'position': position,
        'label': label,
      });
    }
  }

  String _placeholders(int count) => List.filled(count, '?').join(', ');
}
