import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_draft.dart';
import '../../domain/entities/goal_milestone.dart';

/// Translates between `goals` rows and goals.
abstract final class GoalRowModel {
  static const statusNames = {
    GoalStatus.planned: 'planned',
    GoalStatus.inProgress: 'in_progress',
    GoalStatus.done: 'done',
    GoalStatus.abandoned: 'abandoned',
  };

  /// A new goal: not a favorite, created now, completed now when saved as Done.
  static Map<String, Object?> newRowOf(GoalDraft draft, int now) => {
    ...rowOf(
      draft,
      now,
      completedAt: draft.status == GoalStatus.done ? now : null,
    ),
    'is_favorite': 0,
    'created_at': now,
  };

  /// The values of a save, keeping `created_at` and `is_favorite`.
  static Map<String, Object?> rowOf(
    GoalDraft draft,
    int now, {
    required int? completedAt,
  }) => {
    'title': draft.title,
    'why_it_matters': _optional(draft.whyItMatters),
    'area': _optional(draft.area),
    'target_date': switch (draft.targetDate) {
      final date? => _encodeDate(date),
      null => null,
    },
    'status': statusNames[draft.status],
    'progress': draft.progress,
    'completed_at': completedAt,
    'updated_at': now,
  };

  static Goal goalOf(
    Map<String, Object?> row, {
    required List<GoalMilestone> milestones,
    required List<String> tags,
  }) => Goal(
    id: row['id']! as int,
    title: row['title']! as String,
    whyItMatters: row['why_it_matters'] as String?,
    area: row['area'] as String?,
    targetDate: switch (row['target_date']) {
      final String date => _decodeDate(date),
      _ => null,
    },
    status: statusOf(row['status']! as String),
    progress: row['progress']! as int,
    completedAt: switch (row['completed_at']) {
      final int time => _decodeTime(time),
      _ => null,
    },
    isFavorite: (row['is_favorite']! as int) == 1,
    milestones: milestones,
    tags: tags,
    createdAt: _decodeTime(row['created_at']! as int),
    updatedAt: _decodeTime(row['updated_at']! as int),
  );

  static GoalStatus statusOf(String name) =>
      statusNames.entries.firstWhere((entry) => entry.value == name).key;

  static String? _optional(String value) => value.trim().isEmpty ? null : value;

  /// `YYYY-MM-DD`, which also sorts by date.
  static String _encodeDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime _decodeDate(String date) => DateTime.parse(date);

  static DateTime _decodeTime(int epochMilliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(epochMilliseconds);
}
