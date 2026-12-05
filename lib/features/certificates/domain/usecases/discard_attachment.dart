import '../entities/certificate_draft.dart';
import '../repositories/attachment_repository.dart';

/// Removes a chosen file that will not be saved.
final class DiscardAttachment {
  const DiscardAttachment(this._attachments);

  final AttachmentRepository _attachments;

  Future<void> call(StagedFile file) => _attachments.discard(file);
}
