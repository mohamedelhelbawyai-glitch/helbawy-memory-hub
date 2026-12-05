import '../../../../core/result.dart';
import '../entities/attach_outcome.dart';
import '../entities/certificate_draft.dart';

abstract interface class AttachmentRepository {
  /// Lets the owner choose a file and keeps a private copy of it. Fails with
  /// `permissionDenied` when the source may not be used.
  Future<Result<AttachOutcome>> attach(AttachSource source);

  /// Removes a copy that no certificate will use.
  Future<void> discard(StagedFile file);
}
