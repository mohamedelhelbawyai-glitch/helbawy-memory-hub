import '../../../../core/result.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

final class GetNote {
  const GetNote(this._notes);

  final NoteRepository _notes;

  Future<Result<Note>> call(int id) => _notes.find(id);
}
