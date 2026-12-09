import '../../../../core/result.dart';
import '../repositories/note_draft_repository.dart';

final class DiscardNoteDraft {
  const DiscardNoteDraft(this._drafts);

  final NoteDraftRepository _drafts;

  Future<Result<void>> call(String draftKey) => _drafts.deleteDraft(draftKey);
}
