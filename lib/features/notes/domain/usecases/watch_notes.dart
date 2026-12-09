import '../repositories/note_repository.dart';

final class WatchNotes {
  const WatchNotes(this._notes);

  final NoteRepository _notes;

  Stream<void> call() => _notes.changes;
}
