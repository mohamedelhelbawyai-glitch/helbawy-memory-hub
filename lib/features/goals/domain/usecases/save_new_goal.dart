import '../../../../core/result.dart';
import '../entities/goal_draft.dart';
import '../repositories/goal_repository.dart';

final class SaveNewGoal {
  const SaveNewGoal(this._goals);

  final GoalRepository _goals;

  Future<Result<int>> call(GoalDraft draft) =>
      _goals.create(draft.resolvedForSave());
}
