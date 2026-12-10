part of 'goal_deletion_cubit.dart';

sealed class GoalDeletionState extends Equatable {
  const GoalDeletionState({this.deleteFailureCount = 0});

  /// Grows with every delete that could not be stored.
  final int deleteFailureCount;

  /// The same state with one more failed delete.
  GoalDeletionState withDeleteFailure();

  @override
  List<Object?> get props => [deleteFailureCount];
}

final class GoalDeletionIdleState extends GoalDeletionState {
  const GoalDeletionIdleState({super.deleteFailureCount});

  @override
  GoalDeletionState withDeleteFailure() =>
      GoalDeletionIdleState(deleteFailureCount: deleteFailureCount + 1);
}

/// A delete that can be taken back until [deadline].
final class GoalDeletionPendingState extends GoalDeletionState {
  const GoalDeletionPendingState({
    required this.goalId,
    required this.deadline,
    required this.offerId,
    this.undoFailureCount = 0,
    super.deleteFailureCount,
  });

  final int goalId;
  final DateTime deadline;

  /// Grows with every new delete, so each offer is told apart.
  final int offerId;

  /// Grows with every Undo that could not be stored.
  final int undoFailureCount;

  /// Equal for the same offer, whatever else the state counts.
  Object get offer => (goalId, deadline, undoFailureCount, offerId);

  @override
  GoalDeletionState withDeleteFailure() => GoalDeletionPendingState(
    goalId: goalId,
    deadline: deadline,
    offerId: offerId,
    undoFailureCount: undoFailureCount,
    deleteFailureCount: deleteFailureCount + 1,
  );

  @override
  List<Object?> get props => [
    ...super.props,
    goalId,
    deadline,
    undoFailureCount,
    offerId,
  ];
}

final class GoalDeletionRestoredState extends GoalDeletionState {
  const GoalDeletionRestoredState(this.goalId, {super.deleteFailureCount});

  final int goalId;

  @override
  GoalDeletionState withDeleteFailure() => GoalDeletionRestoredState(
    goalId,
    deleteFailureCount: deleteFailureCount + 1,
  );

  @override
  List<Object?> get props => [...super.props, goalId];
}
