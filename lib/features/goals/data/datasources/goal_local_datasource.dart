import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../handlers/database/app_database.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_completion.dart';
import '../../domain/entities/goal_draft.dart';
import '../../domain/entities/goal_milestone.dart';
import '../models/goal_milestone_row_model.dart';
import '../models/goal_row_model.dart';

/// No visible, or no deleted, goal has the requested ID.
final class MissingGoal implements Exception {
  const MissingGoal();
}

/// SQLite persistence for goals, their milestones and tags.
class GoalLocalDatasource {
  const GoalLocalDatasource(this._database);

  static const _visible = 'deleted_at IS NULL';
  static const _listOrder = 'updated_at DESC, created_at DESC, id DESC';

  final AppDatabase _database;

  Future<List<Goal>> readVisible({int? id}) => _readGoals(
    where: id == null ? _visible : '$_visible AND id = ?',
    whereArgs: [?id],
  );

  Future<List<Goal>> readInProgress({required int limit}) => _readGoals(
    where: '$_visible AND status = ?',
    whereArgs: [GoalRowModel.statusNames[GoalStatus.inProgress]],
    limit: limit,
  );

  Future<int> countVisible() async {
    final db = await _database.open();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM goals WHERE $_visible',
    );
    return rows.single.values.single! as int;
  }

  Future<int> insert(GoalDraft draft, {required DateTime now}) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final id = await txn.insert(
        'goals',
        GoalRowModel.newRowOf(draft, now.millisecondsSinceEpoch),
      );
      await _insertChildren(txn, id, draft);
      return id;
    });
  }

  Future<void> update(int id, GoalDraft draft, {required DateTime now}) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final rows = await txn.query(
        'goals',
        columns: const ['status', 'completed_at'],
        where: '$_visible AND id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) throw const MissingGoal();
      final previous = rows.single;
      final completedAt = GoalCompletion.dateFor(
        newStatus: draft.status,
        previousStatus: GoalRowModel.statusOf(previous['status']! as String),
        previousDate: switch (previous['completed_at']) {
          final int time => DateTime.fromMillisecondsSinceEpoch(time),
          _ => null,
        },
        now: now,
      );
      await txn.update(
        'goals',
        GoalRowModel.rowOf(
          draft,
          now.millisecondsSinceEpoch,
          completedAt: completedAt?.millisecondsSinceEpoch,
        ),
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'goal_milestones',
        where: 'goal_id = ?',
        whereArgs: [id],
      );
      await txn.delete('goal_tags', where: 'goal_id = ?', whereArgs: [id]);
      await _insertChildren(txn, id, draft);
    });
  }

  Future<void> saveTracking(Goal goal, {required DateTime now}) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final changed = await txn.update(
        'goals',
        {
          'progress': goal.progress,
          'status': GoalRowModel.statusNames[goal.status],
          'updated_at': now.millisecondsSinceEpoch,
        },
        where: '$_visible AND id = ?',
        whereArgs: [goal.id],
      );
      if (changed == 0) throw const MissingGoal();
      for (final milestone in goal.milestones) {
        await txn.update(
          'goal_milestones',
          {'is_done': milestone.isDone ? 1 : 0},
          where: 'id = ? AND goal_id = ?',
          whereArgs: [milestone.id, goal.id],
        );
      }
    });
  }

  Future<void> markDone(int id, {required DateTime now}) async {
    final db = await _database.open();
    await db.transaction((txn) async {
      final time = now.millisecondsSinceEpoch;
      final done = GoalRowModel.statusNames[GoalStatus.done];
      final changed = await txn.update(
        'goals',
        {'status': done, 'completed_at': time, 'updated_at': time},
        where: '$_visible AND id = ? AND status != ?',
        whereArgs: [id, done],
      );
      if (changed > 0) return;
      final visible = await txn.query(
        'goals',
        columns: const ['id'],
        where: '$_visible AND id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (visible.isEmpty) throw const MissingGoal();
    });
  }

  Future<void> setFavorite(int id, {required bool isFavorite}) async {
    final db = await _database.open();
    final changed = await db.update(
      'goals',
      {'is_favorite': isFavorite ? 1 : 0},
      where: '$_visible AND id = ?',
      whereArgs: [id],
    );
    if (changed == 0) throw const MissingGoal();
  }

  Future<void> markDeleted(int id, {required DateTime now}) async {
    final db = await _database.open();
    final changed = await db.update(
      'goals',
      {'deleted_at': now.millisecondsSinceEpoch},
      where: '$_visible AND id = ?',
      whereArgs: [id],
    );
    if (changed == 0) throw const MissingGoal();
  }

  Future<void> unmarkDeleted(int id) async {
    final db = await _database.open();
    final changed = await db.update(
      'goals',
      {'deleted_at': null},
      where: 'deleted_at IS NOT NULL AND id = ?',
      whereArgs: [id],
    );
    if (changed == 0) throw const MissingGoal();
  }

  Future<List<Goal>> _readGoals({
    required String where,
    required List<Object?> whereArgs,
    int? limit,
  }) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      final rows = await txn.query(
        'goals',
        where: where,
        whereArgs: whereArgs,
        orderBy: _listOrder,
        limit: limit,
      );
      final ids = [for (final row in rows) row['id']! as int];
      final milestones = await _readMilestones(txn, ids);
      final tags = await _readTags(txn, ids);
      return [
        for (final row in rows)
          GoalRowModel.goalOf(
            row,
            milestones: milestones[row['id']] ?? const [],
            tags: tags[row['id']] ?? const [],
          ),
      ];
    });
  }

  Future<Map<Object?, List<GoalMilestone>>> _readMilestones(
    DatabaseExecutor db,
    List<int> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final rows = await db.query(
      'goal_milestones',
      where: 'goal_id IN (${_placeholders(ids.length)})',
      whereArgs: ids,
      orderBy: 'goal_id, position',
    );
    final milestones = <Object?, List<GoalMilestone>>{};
    for (final row in rows) {
      (milestones[row['goal_id']] ??= []).add(
        GoalMilestoneRowModel.milestoneOf(row),
      );
    }
    return milestones;
  }

  Future<Map<Object?, List<String>>> _readTags(
    DatabaseExecutor db,
    List<int> ids,
  ) async {
    if (ids.isEmpty) return const {};
    final rows = await db.query(
      'goal_tags',
      where: 'goal_id IN (${_placeholders(ids.length)})',
      whereArgs: ids,
      orderBy: 'goal_id, position',
    );
    final tags = <Object?, List<String>>{};
    for (final row in rows) {
      (tags[row['goal_id']] ??= []).add(row['label']! as String);
    }
    return tags;
  }

  String _placeholders(int count) => List.filled(count, '?').join(', ');

  Future<void> _insertChildren(
    DatabaseExecutor db,
    int id,
    GoalDraft draft,
  ) async {
    for (final (position, milestone) in draft.milestones.indexed) {
      await db.insert(
        'goal_milestones',
        GoalMilestoneRowModel.rowOf(id, position, milestone),
      );
    }
    for (final (position, label) in draft.tags.indexed) {
      await db.insert('goal_tags', {
        'goal_id': id,
        'position': position,
        'label': label,
      });
    }
  }
}
