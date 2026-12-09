import '../../../../core/result.dart';
import '../entities/note_draft.dart';
import '../repositories/note_draft_repository.dart';

final class GetNoteDraft {
  const GetNoteDraft(this._drafts);

  final NoteDraftRepository _drafts;

  Future<Result<NoteDraft?>> call(String draftKey) =>
      _drafts.findDraft(draftKey);
}
