import '../../domain/entities/goal_milestone.dart';
import '../../domain/entities/goal_milestone_draft.dart';

/// Translates between `goal_milestones` rows and milestones.
abstract final class GoalMilestoneRowModel {
  static Map<String, Object?> rowOf(
    int goalId,
    int position,
    GoalMilestoneDraft milestone,
  ) => {
    'goal_id': goalId,
    'position': position,
    'title': milestone.title,
    'is_done': milestone.isDone ? 1 : 0,
  };

  static GoalMilestone milestoneOf(Map<String, Object?> row) => GoalMilestone(
    id: row['id']! as int,
    title: row['title']! as String,
    isDone: (row['is_done']! as int) == 1,
  );
}
