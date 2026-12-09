import '../../../../core/result.dart';
import '../repositories/note_repository.dart';

final class SetNoteFavorite {
  const SetNoteFavorite(this._notes);

  final NoteRepository _notes;

  Future<Result<void>> call(int id, {required bool isFavorite}) =>
      _notes.setFavorite(id, isFavorite: isFavorite);
}
