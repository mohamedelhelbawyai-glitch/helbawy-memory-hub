import '../../../../core/result.dart';
import '../repositories/goal_repository.dart';

final class SetGoalFavorite {
  const SetGoalFavorite(this._goals);

  final GoalRepository _goals;

  Future<Result<void>> call(int id, {required bool isFavorite}) =>
      _goals.setFavorite(id, isFavorite: isFavorite);
}
