import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../../../shared/local_data/domain/data_changes.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_draft.dart';
import '../../domain/repositories/goal_repository.dart';
import '../datasources/goal_local_datasource.dart';

final class GoalRepositoryImpl implements GoalRepository {
  GoalRepositoryImpl(
    this._records,
    this._cleanup,
    this._now, {
    DataChanges? changes,
  }) : _bus = changes ?? DataChanges();

  /// `ENOSPC` and `SQLITE_FULL`.
  static const _noSpaceError = 28;
  static const _databaseFullError = 13;

  final GoalLocalDatasource _records;
  final StartupCleanup _cleanup;
  final Clock _now;
  final DataChanges _bus;

  @override
  Stream<void> get changes => _bus.changes;

  @override
  Future<Result<List<Goal>>> list() => _read(_records.readVisible);

  @override
  Future<Result<List<Goal>>> listInProgress({required int limit}) =>
      _read(() => _records.readInProgress(limit: limit));

  @override
  Future<Result<int>> count() => _read(_records.countVisible);

  @override
  Future<Result<Goal>> find(int id) async {
    final found = await _read(() => _records.readVisible(id: id));
    return switch (found) {
      Success(value: [final goal, ...]) => Success(goal),
      Success() => const Failed(Failure(FailureKind.notFound)),
      Failed(:final failure) => Failed(failure),
    };
  }

  @override
  Future<Result<int>> create(GoalDraft draft) =>
      _write(() => _records.insert(draft, now: _now()));

  @override
  Future<Result<void>> update(int id, GoalDraft draft) =>
      _write(() => _records.update(id, draft, now: _now()));

  @override
  Future<Result<void>> saveTracking(Goal goal) =>
      _write(() => _records.saveTracking(goal, now: _now()));

  @override
  Future<Result<void>> markDone(int id) =>
      _write(() => _records.markDone(id, now: _now()));

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) =>
      _write(() => _records.setFavorite(id, isFavorite: isFavorite));

  @override
  Future<Result<void>> delete(int id) =>
      _write(() => _records.markDeleted(id, now: _now()));

  @override
  Future<Result<void>> restore(int id) =>
      _write(() => _records.unmarkDeleted(id));

  Future<Result<T>> _write<T>(Future<T> Function() change) async {
    try {
      await _cleanup.run();
      final value = await change();
      _bus.notify();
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
    if (exception is MissingGoal) return FailureKind.notFound;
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
