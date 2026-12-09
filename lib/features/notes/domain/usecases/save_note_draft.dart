import '../../../../core/result.dart';
import '../entities/note_draft.dart';
import '../repositories/note_draft_repository.dart';

final class SaveNoteDraft {
  const SaveNoteDraft(this._drafts);

  final NoteDraftRepository _drafts;

  Future<Result<void>> call(NoteDraft draft) => _drafts.saveDraft(draft);
}
