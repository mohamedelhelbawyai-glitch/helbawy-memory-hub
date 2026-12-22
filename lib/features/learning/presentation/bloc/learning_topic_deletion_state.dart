part of 'learning_topic_deletion_cubit.dart';

sealed class LearningTopicDeletionState extends Equatable {
  const LearningTopicDeletionState({this.deleteFailureCount = 0});

  /// Grows with every delete that could not be stored.
  final int deleteFailureCount;

  /// The same state with one more failed delete.
  LearningTopicDeletionState withDeleteFailure();

  @override
  List<Object?> get props => [deleteFailureCount];
}

final class LearningTopicDeletionIdleState extends LearningTopicDeletionState {
  const LearningTopicDeletionIdleState({super.deleteFailureCount});

  @override
  LearningTopicDeletionState withDeleteFailure() =>
      LearningTopicDeletionIdleState(
        deleteFailureCount: deleteFailureCount + 1,
      );
}

/// A delete that can be taken back until [deadline].
final class LearningTopicDeletionPendingState
    extends LearningTopicDeletionState {
  const LearningTopicDeletionPendingState({
    required this.topicId,
    required this.deadline,
    required this.offerId,
    this.undoFailureCount = 0,
    super.deleteFailureCount,
  });

  final int topicId;
  final DateTime deadline;

  /// Grows with every new delete, so each offer is told apart.
  final int offerId;

  /// Grows with every Undo that could not be stored.
  final int undoFailureCount;

  /// Equal for the same offer, whatever else the state counts.
  Object get offer => (topicId, deadline, undoFailureCount, offerId);

  @override
  LearningTopicDeletionState withDeleteFailure() =>
      LearningTopicDeletionPendingState(
        topicId: topicId,
        deadline: deadline,
        offerId: offerId,
        undoFailureCount: undoFailureCount,
        deleteFailureCount: deleteFailureCount + 1,
      );

  @override
  List<Object?> get props => [
    ...super.props,
    topicId,
    deadline,
    undoFailureCount,
    offerId,
  ];
}

final class LearningTopicDeletionRestoredState
    extends LearningTopicDeletionState {
  const LearningTopicDeletionRestoredState(
    this.topicId, {
    super.deleteFailureCount,
  });

  final int topicId;

  @override
  LearningTopicDeletionState withDeleteFailure() =>
      LearningTopicDeletionRestoredState(
        topicId,
        deleteFailureCount: deleteFailureCount + 1,
      );

  @override
  List<Object?> get props => [...super.props, topicId];
}
