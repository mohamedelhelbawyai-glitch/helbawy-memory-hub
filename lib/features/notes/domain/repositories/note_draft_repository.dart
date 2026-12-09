import '../../../../core/result.dart';
import '../entities/note_draft.dart';

abstract interface class NoteDraftRepository {
  /// Emits after every change to stored note drafts.
  Stream<void> get changes;

  /// Most recently updated active draft (`'new'` or `'edit:<visible note>'`).
  Future<Result<NoteDraft?>> mostRecentDraft();

  Future<Result<NoteDraft?>> findDraft(String draftKey);

  Future<Result<void>> saveDraft(NoteDraft draft);

  Future<Result<void>> deleteDraft(String draftKey);
}
