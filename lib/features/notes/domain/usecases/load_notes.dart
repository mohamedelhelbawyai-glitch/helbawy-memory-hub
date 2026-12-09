import '../../../../core/result.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

final class LoadNotes {
  const LoadNotes(this._notes);

  final NoteRepository _notes;

  Future<Result<List<Note>>> call() => _notes.list();
}
