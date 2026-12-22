part of 'skill_deletion_cubit.dart';

sealed class SkillDeletionState extends Equatable {
  const SkillDeletionState({this.deleteFailureCount = 0});

  /// Grows with every delete that could not be stored.
  final int deleteFailureCount;

  /// The same state with one more failed delete.
  SkillDeletionState withDeleteFailure();

  @override
  List<Object?> get props => [deleteFailureCount];
}

final class SkillDeletionIdleState extends SkillDeletionState {
  const SkillDeletionIdleState({super.deleteFailureCount});

  @override
  SkillDeletionState withDeleteFailure() =>
      SkillDeletionIdleState(deleteFailureCount: deleteFailureCount + 1);
}

/// A delete that can be taken back until [deadline].
final class SkillDeletionPendingState extends SkillDeletionState {
  const SkillDeletionPendingState({
    required this.skillId,
    required this.deadline,
    required this.offerId,
    this.undoFailureCount = 0,
    super.deleteFailureCount,
  });

  final int skillId;
  final DateTime deadline;

  /// Grows with every new delete, so each offer is told apart.
  final int offerId;

  /// Grows with every Undo that could not be stored.
  final int undoFailureCount;

  /// Equal for the same offer, whatever else the state counts.
  Object get offer => (skillId, deadline, undoFailureCount, offerId);

  @override
  SkillDeletionState withDeleteFailure() => SkillDeletionPendingState(
    skillId: skillId,
    deadline: deadline,
    offerId: offerId,
    undoFailureCount: undoFailureCount,
    deleteFailureCount: deleteFailureCount + 1,
  );

  @override
  List<Object?> get props => [
    ...super.props,
    skillId,
    deadline,
    undoFailureCount,
    offerId,
  ];
}

final class SkillDeletionRestoredState extends SkillDeletionState {
  const SkillDeletionRestoredState(this.skillId, {super.deleteFailureCount});

  final int skillId;

  @override
  SkillDeletionState withDeleteFailure() => SkillDeletionRestoredState(
    skillId,
    deleteFailureCount: deleteFailureCount + 1,
  );

  @override
  List<Object?> get props => [...super.props, skillId];
}
