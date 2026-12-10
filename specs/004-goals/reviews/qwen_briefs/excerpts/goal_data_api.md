// Under test (written after the test):
// package:my_hub/features/goals/data/datasources/goal_local_datasource.dart
class GoalLocalDatasource { const GoalLocalDatasource(AppDatabase database);
  Future<int> insert(GoalDraft draft, {required DateTime now}); ... }
// package:my_hub/features/goals/data/repositories/goal_repository_impl.dart
final class GoalRepositoryImpl implements GoalRepository { GoalRepositoryImpl(GoalLocalDatasource records, StartupCleanup cleanup, Clock now); }
// package:my_hub/features/goals/data/repositories/goal_count_impl.dart
final class GoalCountImpl implements GoalCount { const GoalCountImpl(GoalRepository goals); Stream<Result<int>> watch(); }
// package:my_hub/features/goals/data/repositories/goals_in_progress_impl.dart
final class GoalsInProgressImpl implements GoalsInProgress { const GoalsInProgressImpl(GoalRepository goals); Stream<Result<List<GoalSummary>>> watch({required int limit}); Future<Result<void>> setFavorite(int goalId, {required bool isFavorite}); }
// GoalRepository: changes, list(), listInProgress({required int limit}), count(), find(int), create(GoalDraft) -> id, update(int, GoalDraft),
//   saveTracking(Goal), markDone(int), setFavorite(int, {required bool isFavorite}), delete(int), restore(int). All return Future<Result<...>>.
//   find of a deleted or absent goal fails with FailureKind.notFound; update/saveTracking/markDone/setFavorite/delete of a missing goal fail with notFound.
//   create stores the draft as given (status, progress, milestones in order with ids, tags in order); completedAt = now when the draft status is done, else null.
//   update sets updatedAt = now, keeps createdAt and isFavorite; completedAt: becomes Done -> now, stays Done -> kept, leaves Done -> null.
//   saveTracking stores progress, status and milestone ticks of the goal and sets updatedAt = now.
//   markDone sets status done, completedAt = now, updatedAt = now; no change when already done.
//   setFavorite never changes updatedAt. delete hides the goal (list, count, listInProgress); restore brings every value back unchanged.
// Entities: GoalDraft({title, whyItMatters, area, targetDate, status = GoalStatus.planned, progress = 0, milestones = const [], tags = const []});
//   GoalMilestoneDraft({required int key, String title = '', bool isDone = false}); Goal has id, title, whyItMatters (String?), area (String?), targetDate,
//   status, progress, completedAt, isFavorite, milestones (List<GoalMilestone> with id, title, isDone), tags, createdAt, updatedAt; Goal.withMilestoneDone(int milestoneId, {required bool isDone}); Goal.withSliderProgress(double).
// GoalSummary has id, title, ...; Goal.summary.
// Imports for entities: package:my_hub/features/goals/domain/entities/goal_draft.dart, goal_milestone_draft.dart; package:my_hub/shared/goal_overview/domain/entities/goal_status.dart
