import '../../../../core/result.dart';
import '../entities/attach_outcome.dart';
import '../repositories/attachment_repository.dart';

/// Chooses a file and keeps a private copy of it.
final class AttachFile {
  const AttachFile(this._attachments);

  final AttachmentRepository _attachments;

  Future<Result<AttachOutcome>> call(AttachSource source) =>
      _attachments.attach(source);
}
