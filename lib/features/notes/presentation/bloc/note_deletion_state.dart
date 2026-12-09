part of 'note_deletion_cubit.dart';

sealed class NoteDeletionState extends Equatable {
  const NoteDeletionState({this.deleteFailureCount = 0});

  /// Grows with every delete that could not be stored.
  final int deleteFailureCount;

  /// The same state with one more failed delete.
  NoteDeletionState withDeleteFailure();

  @override
  List<Object?> get props => [deleteFailureCount];
}

final class NoteDeletionIdleState extends NoteDeletionState {
  const NoteDeletionIdleState({super.deleteFailureCount});

  @override
  NoteDeletionState withDeleteFailure() =>
      NoteDeletionIdleState(deleteFailureCount: deleteFailureCount + 1);
}

/// A delete that can be taken back until [deadline].
final class NoteDeletionPendingState extends NoteDeletionState {
  const NoteDeletionPendingState({
    required this.noteIds,
    required this.deadline,
    required this.offerId,
    this.undoFailureCount = 0,
    super.deleteFailureCount,
  });

  final List<int> noteIds;
  final DateTime deadline;

  /// Grows with every new delete, so each offer is told apart.
  final int offerId;

  /// Grows with every Undo that could not be stored.
  final int undoFailureCount;

  /// Equal for the same offer, whatever else the state counts.
  Object get offer => (noteIds.join(','), deadline, undoFailureCount, offerId);

  @override
  NoteDeletionState withDeleteFailure() => NoteDeletionPendingState(
    noteIds: noteIds,
    deadline: deadline,
    offerId: offerId,
    undoFailureCount: undoFailureCount,
    deleteFailureCount: deleteFailureCount + 1,
  );

  @override
  List<Object?> get props => [
    ...super.props,
    noteIds,
    deadline,
    undoFailureCount,
    offerId,
  ];
}

final class NoteDeletionRestoredState extends NoteDeletionState {
  const NoteDeletionRestoredState(this.noteIds, {super.deleteFailureCount});

  final List<int> noteIds;

  @override
  NoteDeletionState withDeleteFailure() => NoteDeletionRestoredState(
    noteIds,
    deleteFailureCount: deleteFailureCount + 1,
  );

  @override
  List<Object?> get props => [...super.props, noteIds];
}
