import '../../../../core/result.dart';
import '../entities/note_draft.dart';
import '../repositories/note_draft_repository.dart';

final class GetActiveNoteDraft {
  const GetActiveNoteDraft(this._drafts);

  final NoteDraftRepository _drafts;

  Future<Result<NoteDraft?>> call() => _drafts.mostRecentDraft();
}
