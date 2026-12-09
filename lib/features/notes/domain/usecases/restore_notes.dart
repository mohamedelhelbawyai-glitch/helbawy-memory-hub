import '../../../../core/result.dart';
import '../repositories/note_repository.dart';

final class RestoreNotes {
  const RestoreNotes(this._notes);

  final NoteRepository _notes;

  Future<Result<void>> call(List<int> ids) => _notes.restoreMany(ids);
}
