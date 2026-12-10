import '../../../../core/result.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

/// Stores the progress chosen with the slider; succeeds with the saved goal.
final class SetGoalProgress {
  const SetGoalProgress(this._goals);

  final GoalRepository _goals;

  Future<Result<Goal>> call(Goal goal, double sliderValue) async {
    final updated = goal.withSliderProgress(sliderValue);
    return switch (await _goals.saveTracking(updated)) {
      Success() => Success(updated),
      Failed(:final failure) => Failed(failure),
    };
  }
}
