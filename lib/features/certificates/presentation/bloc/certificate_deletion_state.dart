part of 'certificate_deletion_cubit.dart';

sealed class CertificateDeletionState extends Equatable {
  const CertificateDeletionState({this.deleteFailureCount = 0});

  /// Grows with every delete that could not be stored.
  final int deleteFailureCount;

  /// The same state with one more failed delete.
  CertificateDeletionState withDeleteFailure();

  @override
  List<Object?> get props => [deleteFailureCount];
}

final class CertificateDeletionIdleState extends CertificateDeletionState {
  const CertificateDeletionIdleState({super.deleteFailureCount});

  @override
  CertificateDeletionState withDeleteFailure() =>
      CertificateDeletionIdleState(deleteFailureCount: deleteFailureCount + 1);
}

/// A delete that can be taken back until [deadline].
final class CertificateDeletionPendingState extends CertificateDeletionState {
  const CertificateDeletionPendingState({
    required this.certificateId,
    required this.deadline,
    this.undoFailureCount = 0,
    super.deleteFailureCount,
  });

  final int certificateId;
  final DateTime deadline;

  /// Grows with every Undo that could not be stored.
  final int undoFailureCount;

  /// Equal for the same offer, whatever else the state counts.
  Object get offer => (certificateId, deadline, undoFailureCount);

  @override
  CertificateDeletionState withDeleteFailure() =>
      CertificateDeletionPendingState(
        certificateId: certificateId,
        deadline: deadline,
        undoFailureCount: undoFailureCount,
        deleteFailureCount: deleteFailureCount + 1,
      );

  @override
  List<Object?> get props => [
    ...super.props,
    certificateId,
    deadline,
    undoFailureCount,
  ];
}

final class CertificateDeletionRestoredState extends CertificateDeletionState {
  const CertificateDeletionRestoredState(
    this.certificateId, {
    super.deleteFailureCount,
  });

  final int certificateId;

  @override
  CertificateDeletionState withDeleteFailure() =>
      CertificateDeletionRestoredState(
        certificateId,
        deleteFailureCount: deleteFailureCount + 1,
      );

  @override
  List<Object?> get props => [...super.props, certificateId];
}
