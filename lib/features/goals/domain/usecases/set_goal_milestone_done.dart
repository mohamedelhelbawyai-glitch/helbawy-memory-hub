import '../../../../core/result.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

/// Ticks or unticks one milestone and stores the new progress; succeeds with
/// the saved goal.
final class SetGoalMilestoneDone {
  const SetGoalMilestoneDone(this._goals);

  final GoalRepository _goals;

  Future<Result<Goal>> call(
    Goal goal,
    int milestoneId, {
    required bool isDone,
  }) async {
    final updated = goal.withMilestoneDone(milestoneId, isDone: isDone);
    return switch (await _goals.saveTracking(updated)) {
      Success() => Success(updated),
      Failed(:final failure) => Failed(failure),
    };
  }
}
