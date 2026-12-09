import 'dart:async';
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/repositories/note_draft_repository.dart';
import '../datasources/note_local_datasource.dart';

final class NoteDraftRepositoryImpl implements NoteDraftRepository {
  NoteDraftRepositoryImpl(this._records, this._cleanup, this._now);

  static const _noSpaceError = 28;
  static const _databaseFullError = 13;
  static const _constraintError = 19;

  final NoteLocalDatasource _records;
  final StartupCleanup _cleanup;
  final Clock _now;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  void notifyChanged() {
    if (!_changes.isClosed) _changes.add(null);
  }

  @override
  Future<Result<NoteDraft?>> mostRecentDraft() =>
      _read(_records.readMostRecentDraft);

  @override
  Future<Result<NoteDraft?>> findDraft(String draftKey) =>
      _read(() => _records.readDraft(draftKey));

  @override
  Future<Result<void>> saveDraft(NoteDraft draft) =>
      _write(() => _records.upsertDraft(draft, now: _now()));

  @override
  Future<Result<void>> deleteDraft(String draftKey) =>
      _write(() => _records.deleteDraft(draftKey));

  Future<Result<T>> _write<T>(Future<T> Function() change) async {
    try {
      await _cleanup.run();
      final value = await change();
      notifyChanged();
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
    if (exception is DatabaseException) {
      final primary = (exception.getResultCode() ?? 0) & 0xff;
      if (primary == _databaseFullError) return FailureKind.storageFull;
      if (primary == _constraintError) return FailureKind.notFound;
    }
    if (exception is FileSystemException &&
        exception.osError?.errorCode == _noSpaceError) {
      return FailureKind.storageFull;
    }
    return FailureKind.saveFailed;
  }
}
