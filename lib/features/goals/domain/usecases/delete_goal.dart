import '../../../../core/result.dart';
import '../repositories/goal_repository.dart';

final class DeleteGoal {
  const DeleteGoal(this._goals);

  /// How long a delete can be undone.
  static const undoWindow = Duration(seconds: 5);

  final GoalRepository _goals;

  Future<Result<void>> call(int id) => _goals.delete(id);
}
