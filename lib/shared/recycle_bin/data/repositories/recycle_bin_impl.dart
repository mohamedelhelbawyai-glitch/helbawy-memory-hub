import 'dart:io';

import '../../../../core/result.dart';
import '../../../entry_catalog/domain/entities/entry_ref.dart';
import '../../../local_data/data/repositories/startup_cleanup.dart';
import '../../../local_data/domain/data_changes.dart';
import '../../domain/entities/deleted_entry.dart';
import '../../domain/repositories/recycle_bin.dart';
import 'deleted_entry_store.dart';

final class RecycleBinImpl implements RecycleBin {
  RecycleBinImpl(this._store, this._cleanup, this._bus);

  final DeletedEntryStore _store;
  final StartupCleanup _cleanup;
  final DataChanges _bus;

  @override
  Stream<void> get changes => _bus.changes;

  @override
  Future<Result<List<DeletedEntry>>> list() =>
      Result.guard(FailureKind.storageUnreadable, () async {
        await _cleanup.run();
        return _store.list();
      });

  @override
  Future<Result<void>> restore(EntryRef ref) =>
      _change(() => _store.restore(ref));

  @override
  Future<Result<void>> deletePermanently(EntryRef ref) => _change(() async {
    await _store.deletePermanently(ref);
    await _removeFiles();
  });

  Future<Result<void>> _change(Future<void> Function() action) async {
    try {
      await _cleanup.run();
      await action();
      _bus.notify();
      return const Success(null);
    } catch (exception, stackTrace) {
      return Failed(
        Failure(
          exception is MissingDeletedEntry
              ? FailureKind.notFound
              : FailureKind.actionFailed,
          exception: exception,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  /// The entry is already gone; files that cannot be removed now are removed
  /// at the next start.
  Future<void> _removeFiles() async {
    try {
      await _cleanup.removeListedFiles();
    } on FileSystemException {
      // Left for the next start.
    }
  }
}
