import '../../../../core/result.dart';
import '../entities/note.dart';
import '../entities/note_draft.dart';

abstract interface class NoteRepository {
  /// Emits after every change to stored notes.
  Stream<void> get changes;

  /// Visible notes, newest updatedAt first (tie-broken by createdAt, id).
  Future<Result<List<Note>>> list();

  Future<Result<int>> count();

  /// A deleted or absent note fails with `notFound`.
  Future<Result<Note>> find(int id);

  /// Creates a note and clears any `'new'` draft atomically.
  Future<Result<int>> create(NoteDraft draft);

  /// Updates a visible note and clears its `'edit:$id'` draft atomically.
  Future<Result<void>> update(int id, NoteDraft draft);

  /// Sets favorite without altering `updatedAt`.
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Soft-deletes visible [ids] in one transaction and clears their edit drafts.
  Future<Result<void>> deleteMany(List<int> ids);

  /// Restores soft-deleted [ids] in one transaction, preserving all fields.
  Future<Result<void>> restoreMany(List<int> ids);
}
