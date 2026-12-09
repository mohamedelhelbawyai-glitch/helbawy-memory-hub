import '../../../../core/result.dart';
import '../entities/note_draft.dart';
import '../repositories/note_repository.dart';

final class UpdateNote {
  const UpdateNote(this._notes);

  final NoteRepository _notes;

  Future<Result<void>> call(int id, NoteDraft draft) =>
      _notes.update(id, draft.resolvedForSave());
}
