import '../../../../core/result.dart';
import '../entities/goal_summary.dart';

/// The newest-updated goals in progress, for screens outside that feature.
abstract interface class GoalsInProgress {
  /// Up to [limit] In progress goals, most recently updated first, then a
  /// fresh list after each change. A failure means goals cannot be read.
  Stream<Result<List<GoalSummary>>> watch({required int limit});

  /// Stars or unstars a goal without changing when it was updated.
  Future<Result<void>> setFavorite(int goalId, {required bool isFavorite});
}
