import '../../../../core/result.dart';
import '../entities/goal.dart';
import '../entities/goal_draft.dart';

abstract interface class GoalRepository {
  /// Emits after every change to stored goals.
  Stream<void> get changes;

  /// Visible goals, newest updatedAt first (then createdAt, id).
  Future<Result<List<Goal>>> list();

  /// Visible In progress goals in the same order, at most [limit].
  Future<Result<List<Goal>>> listInProgress({required int limit});

  Future<Result<int>> count();

  /// A deleted or absent goal fails with `notFound`.
  Future<Result<Goal>> find(int id);

  /// Stores a new goal; completes with its id.
  Future<Result<int>> create(GoalDraft draft);

  /// Replaces a visible goal's fields, milestones and tags; sets updatedAt and
  /// the completion date (D3). A deleted or absent goal fails with `notFound`.
  Future<Result<void>> update(int id, GoalDraft draft);

  /// Stores progress, status and milestone ticks of [goal]; sets updatedAt.
  Future<Result<void>> saveTracking(Goal goal);

  /// Status Done, completion date and updatedAt now. No-op when already Done.
  Future<Result<void>> markDone(int id);

  /// Never changes updatedAt (A7).
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Soft delete; milestones and tags stay with the goal.
  Future<Result<void>> delete(int id);

  /// Clears the delete marker only; every other value stays as it was.
  Future<Result<void>> restore(int id);
}
