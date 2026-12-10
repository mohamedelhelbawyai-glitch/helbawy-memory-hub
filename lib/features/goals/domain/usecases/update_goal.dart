import '../../../../core/result.dart';
import '../entities/goal_draft.dart';
import '../repositories/goal_repository.dart';

final class UpdateGoal {
  const UpdateGoal(this._goals);

  final GoalRepository _goals;

  Future<Result<void>> call(int id, GoalDraft draft) =>
      _goals.update(id, draft.resolvedForSave());
}
