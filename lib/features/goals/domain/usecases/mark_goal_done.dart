import '../../../../core/result.dart';
import '../repositories/goal_repository.dart';

final class MarkGoalDone {
  const MarkGoalDone(this._goals);

  final GoalRepository _goals;

  Future<Result<void>> call(int id) => _goals.markDone(id);
}
