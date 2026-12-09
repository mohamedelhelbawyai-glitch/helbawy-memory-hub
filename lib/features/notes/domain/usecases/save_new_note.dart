import '../../../../core/result.dart';
import '../entities/note_draft.dart';
import '../repositories/note_repository.dart';

final class SaveNewNote {
  const SaveNewNote(this._notes);

  final NoteRepository _notes;

  Future<Result<int>> call(NoteDraft draft) =>
      _notes.create(draft.resolvedForSave());
}
