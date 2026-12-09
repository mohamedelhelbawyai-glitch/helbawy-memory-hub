import '../../../../core/result.dart';
import '../repositories/note_repository.dart';

final class DeleteNotes {
  const DeleteNotes(this._notes);

  /// How long a delete can be undone.
  static const undoWindow = Duration(seconds: 5);

  final NoteRepository _notes;

  Future<Result<void>> call(List<int> ids) => _notes.deleteMany(ids);
}
