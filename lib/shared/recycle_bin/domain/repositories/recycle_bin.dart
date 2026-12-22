import '../../../../core/result.dart';
import '../../../entry_catalog/domain/entities/entry_ref.dart';
import '../entities/deleted_entry.dart';

abstract interface class RecycleBin {
  /// Emits after every change to stored entries.
  Stream<void> get changes;

  /// Deleted entries of every type, newest deleted first.
  Future<Result<List<DeletedEntry>>> list();

  /// Clears the delete marker only; every other value stays as it was. An
  /// entry that is not deleted fails with `notFound`.
  Future<Result<void>> restore(EntryRef ref);

  /// Erases a deleted entry, its tags, milestones and files. An entry that is
  /// not deleted fails with `notFound`.
  Future<Result<void>> deletePermanently(EntryRef ref);
}
