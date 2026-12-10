import '../../../../core/result.dart';
import '../entities/goal.dart';
import '../repositories/goal_repository.dart';

final class LoadGoals {
  const LoadGoals(this._goals);

  final GoalRepository _goals;

  Future<Result<List<Goal>>> call() => _goals.list();
}
