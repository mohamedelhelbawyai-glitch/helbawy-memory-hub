import '../entities/note_draft.dart';

enum NoteError { contentRequired }

/// Validates whether a note draft has enough content to save.
final class ValidateNote {
  const ValidateNote();

  Set<NoteError> call(NoteDraft draft) => {
    if (!draft.hasContent) NoteError.contentRequired,
  };
}
