// package:my_hub/features/goals/domain/entities/goal.dart
final class Goal {
  const Goal({required int id, required String title, required String? whyItMatters, required String? area,
    required DateTime? targetDate, required GoalStatus status, required int progress, required DateTime? completedAt,
    required bool isFavorite, required List<GoalMilestone> milestones, required List<String> tags,
    required DateTime createdAt, required DateTime updatedAt});
  // fields with the same names
  GoalSummary get summary;            // id, title, area, targetDate, status, progress, tags, isFavorite copied
  Goal withSliderProgress(double value);   // progress = GoalProgress.snapToStep(value); status = GoalProgress.statusAfterRise(status, progress)
  Goal withMilestoneDone(int milestoneId, {required bool isDone}); // ticks that milestone; progress = GoalProgress.ofMilestones(done, total); status = statusAfterRise(status, progress)
  bool get asksToMarkDone;            // progress == 100 && status != GoalStatus.done
  Goal copyWith({...every field...});
  // value equality over every field
}
// package:my_hub/features/goals/domain/entities/goal_milestone.dart
final class GoalMilestone { const GoalMilestone({required int id, required String title, required bool isDone}); }
// package:my_hub/shared/goal_overview/domain/entities/goal_summary.dart
final class GoalSummary { const GoalSummary({required int id, required String title, required String? area, required DateTime? targetDate, required GoalStatus status, required int progress, required List<String> tags, required bool isFavorite}); // value equality }
// package:my_hub/shared/goal_overview/domain/entities/goal_status.dart
enum GoalStatus { inProgress, planned, done, abandoned }
