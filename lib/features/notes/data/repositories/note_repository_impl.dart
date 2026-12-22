import 'dart:async';
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../../../shared/local_data/domain/data_changes.dart';
import '../../domain/entities/note.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_local_datasource.dart';

final class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl(
    this._records,
    this._cleanup,
    this._now, {
    this.onDraftsChanged,
    DataChanges? changes,
  }) : _bus = changes ?? DataChanges();

  /// `ENOSPC` and `SQLITE_FULL`.
  static const _noSpaceError = 28;
  static const _databaseFullError = 13;

  final NoteLocalDatasource _records;
  final StartupCleanup _cleanup;
  final Clock _now;
  final void Function()? onDraftsChanged;
  final DataChanges _bus;

  @override
  Stream<void> get changes => _bus.changes;

  @override
  Future<Result<List<Note>>> list() => _read(_records.readVisible);

  @override
  Future<Result<int>> count() => _read(_records.countVisible);

  @override
  Future<Result<Note>> find(int id) async {
    final found = await _read(() => _records.readVisible(id: id));
    return switch (found) {
      Success(value: [final note, ...]) => Success(note),
      Success() => const Failed(Failure(FailureKind.notFound)),
      Failed(:final failure) => Failed(failure),
    };
  }

  @override
  Future<Result<int>> create(NoteDraft draft) => _write(
    () => _records.insert(draft, now: _now()),
    alsoChangesDrafts: true,
  );

  @override
  Future<Result<void>> update(int id, NoteDraft draft) => _write(
    () => _records.update(id, draft, now: _now()),
    alsoChangesDrafts: true,
  );

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) =>
      _write(() => _records.setFavorite(id, isFavorite: isFavorite));

  @override
  Future<Result<void>> deleteMany(List<int> ids) => _write(
    () => _records.markDeleted(ids, now: _now()),
    alsoChangesDrafts: true,
  );

  @override
  Future<Result<void>> restoreMany(List<int> ids) =>
      _write(() => _records.unmarkDeleted(ids));

  Future<Result<T>> _write<T>(
    Future<T> Function() change, {
    bool alsoChangesDrafts = false,
  }) async {
    try {
      await _cleanup.run();
      final value = await change();
      _bus.notify();
      if (alsoChangesDrafts) onDraftsChanged?.call();
      return Success(value);
    } catch (exception, stackTrace) {
      return Failed(
        Failure(
          _failureKindOf(exception),
          exception: exception,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  Future<Result<T>> _read<T>(Future<T> Function() query) =>
      Result.guard(FailureKind.storageUnreadable, () async {
        await _cleanup.run();
        return query();
      });

  FailureKind _failureKindOf(Object exception) {
    if (exception is MissingNote) return FailureKind.notFound;
    return _isOutOfStorage(exception)
        ? FailureKind.storageFull
        : FailureKind.saveFailed;
  }

  bool _isOutOfStorage(Object exception) => switch (exception) {
    FileSystemException(:final osError) => osError?.errorCode == _noSpaceError,
    DatabaseException() =>
      ((exception.getResultCode() ?? 0) & 0xff) == _databaseFullError,
    _ => false,
  };
}
