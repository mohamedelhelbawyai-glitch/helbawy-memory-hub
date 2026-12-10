import '../../../../shared/goal_overview/domain/entities/goal_status.dart';

/// When a goal was completed: set on becoming Done, kept while Done, cleared
/// on leaving Done.
abstract final class GoalCompletion {
  static DateTime? dateFor({
    required GoalStatus newStatus,
    required GoalStatus? previousStatus,
    required DateTime? previousDate,
    required DateTime now,
  }) {
    if (newStatus != GoalStatus.done) return null;
    return previousStatus == GoalStatus.done ? previousDate : now;
  }
}
