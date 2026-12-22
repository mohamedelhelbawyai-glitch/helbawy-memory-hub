import 'dart:async';
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/certificate_lookup/domain/repositories/certificate_lookup.dart';
import '../../../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../domain/entities/skill.dart';
import '../../domain/entities/skill_detail.dart';
import '../../domain/entities/skill_draft.dart';
import '../../domain/repositories/skill_repository.dart';
import '../datasources/skill_local_datasource.dart';

final class SkillRepositoryImpl implements SkillRepository {
  SkillRepositoryImpl(
    this._records,
    this._certificates,
    this._cleanup,
    this._now,
  );

  /// `ENOSPC` and `SQLITE_FULL`.
  static const _noSpaceError = 28;
  static const _databaseFullError = 13;

  final SkillLocalDatasource _records;
  final CertificateLookup _certificates;
  final StartupCleanup _cleanup;
  final Clock _now;
  final _skillChanges = StreamController<void>.broadcast();

  /// Skill writes and certificate changes, listened to only while this
  /// stream is.
  @override
  Stream<void> get changes {
    late final StreamController<void> merged;
    final sources = <StreamSubscription<void>>[];
    merged = StreamController(
      onListen: () => sources.addAll([
        _skillChanges.stream.listen(merged.add),
        _certificates.changes.listen(merged.add),
      ]),
      onCancel: () =>
          Future.wait([for (final source in sources) source.cancel()]),
    );
    return merged.stream;
  }

  @override
  Future<Result<List<Skill>>> list() => _read(_records.readVisible);

  @override
  Future<Result<int>> count() => _read(_records.countVisible);

  /// Links whose certificate is deleted are left out; they show again once
  /// it is restored.
  @override
  Future<Result<SkillDetail>> find(int id) async {
    final stored = await _read(
      () async => (
        skills: await _records.readVisible(id: id),
        linkedIds: await _records.readLinkedCertificateIds(id),
      ),
    );
    return switch (stored) {
      Failed(:final failure) => Failed(failure),
      Success(value: (skills: [], linkedIds: _)) => const Failed(
        Failure(FailureKind.notFound),
      ),
      Success(value: (skills: [final skill, ...], :final linkedIds)) =>
        _withVisibleLinks(skill, linkedIds),
    };
  }

  /// Read only once the skill is found, so a missing or unreadable skill costs
  /// no certificate read.
  Future<Result<SkillDetail>> _withVisibleLinks(
    Skill skill,
    Set<int> linkedIds,
  ) async => switch (await _certificates.listVisible()) {
    Failed(:final failure) => Failed(
      Failure(
        FailureKind.storageUnreadable,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    ),
    Success(value: final certificates) => Success(
      SkillDetail(skill, [
        for (final certificate in certificates)
          if (linkedIds.contains(certificate.id)) certificate,
      ]),
    ),
  };

  @override
  Future<Result<int>> create(SkillDraft draft) =>
      _write(() => _records.insert(draft, now: _now()));

  @override
  Future<Result<void>> update(
    int id,
    SkillDraft draft, {
    required Set<int> unlinked,
  }) =>
      _write(() => _records.update(id, draft, unlinked: unlinked, now: _now()));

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
      _skillChanges.add(null);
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
    if (exception is MissingSkill) return FailureKind.notFound;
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
