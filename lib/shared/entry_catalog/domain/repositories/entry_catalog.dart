import '../../../../core/result.dart';
import '../entities/indexed_entry.dart';

abstract interface class EntryCatalog {
  /// Emits after every change to any stored entry.
  Stream<void> get changes;

  /// Every visible entry of every type, newest updatedAt first.
  Future<Result<List<IndexedEntry>>> index();
}
