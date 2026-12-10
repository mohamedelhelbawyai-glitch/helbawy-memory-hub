import '../../../../core/result.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

final class GetGoal {
  const GetGoal(this._goals);

  final GoalRepository _goals;

  Future<Result<Goal>> call(int id) => _goals.find(id);
}
