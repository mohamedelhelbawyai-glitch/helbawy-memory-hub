import 'dart:async';
import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../handlers/file_store_handler.dart';
import '../../../../shared/local_data/data/repositories/startup_cleanup.dart';
import '../../../../shared/local_data/domain/data_changes.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_detail.dart';
import '../../domain/entities/certificate_draft.dart';
import '../../domain/entities/certificate_file.dart';
import '../../domain/repositories/certificate_repository.dart';
import '../datasources/certificate_local_datasource.dart';

final class CertificateRepositoryImpl implements CertificateRepository {
  CertificateRepositoryImpl(
    this._records,
    this._files,
    this._cleanup,
    this._now, {
    DataChanges? changes,
  }) : _bus = changes ?? DataChanges();

  /// `ENOSPC` and `SQLITE_FULL`.
  static const _noSpaceError = 28;
  static const _databaseFullError = 13;

  final CertificateLocalDatasource _records;
  final FileStore _files;
  final StartupCleanup _cleanup;
  final Clock _now;
  final DataChanges _bus;

  @override
  Stream<void> get changes => _bus.changes;

  @override
  Future<Result<List<Certificate>>> list() => _read(_records.readVisible);

  @override
  Future<Result<int>> count() => _read(_records.countVisible);

  @override
  Future<Result<CertificateDetail>> find(int id) async {
    final found = await _read(() => _findDetail(id));
    return switch (found) {
      Success(:final value?) => Success(value),
      Success() => const Failed(Failure(FailureKind.notFound)),
      Failed(:final failure) => Failed(failure),
    };
  }

  @override
  Future<Result<int>> create(CertificateDraft draft) => _write(
    () => switch (draft.attachment) {
      NoAttachment() => _records.insert(draft, null, now: _now()),
      StagedFile(:final file) => _withMovedFile(
        file,
        (stored) => _records.insert(draft, stored, now: _now()),
      ),
      StoredAttachment() => throw StateError(
        'A new certificate has no stored file',
      ),
    },
  );

  @override
  Future<Result<void>> update(int id, CertificateDraft draft) =>
      _write(() async {
        final replaced = await switch (draft.attachment) {
          StoredAttachment() => _keepingFile(id, draft),
          NoAttachment() => _records.updateReplacingFile(
            id,
            draft,
            null,
            now: _now(),
          ),
          StagedFile(:final file) => _withMovedFile(
            file,
            (stored) =>
                _records.updateReplacingFile(id, draft, stored, now: _now()),
          ),
        };
        if (replaced != null) await _removeReplaced(replaced);
      });

  @override
  Future<Result<void>> delete(int id) =>
      _write(() => _records.markDeleted(id, now: _now()));

  @override
  Future<Result<void>> setFavorite(int id, {required bool isFavorite}) =>
      _write(() => _records.setFavorite(id, isFavorite: isFavorite));

  @override
  Future<Result<void>> restore(int id) =>
      _write(() => _records.unmarkDeleted(id));

  Future<String?> _keepingFile(int id, CertificateDraft draft) async {
    await _records.update(id, draft, now: _now());
    return null;
  }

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

  Future<CertificateDetail?> _findDetail(int id) async {
    final matches = await _records.readVisible(id: id);
    if (matches.isEmpty) return null;
    final certificate = matches.single;
    return CertificateDetail(certificate, await _conditionOf(certificate.file));
  }

  Future<FileCondition> _conditionOf(CertificateFile? file) async {
    if (file == null) return const NoFile();
    if (await _files.sizeOf(file.relativePath) != file.sizeBytes) {
      return const UnavailableFile();
    }
    return ReadyFile((await _files.file(file.relativePath)).path);
  }

  /// Moves a staged file into place and runs [commit] with it. Crash safe:
  /// until the row is committed, the file stays listed for removal.
  Future<T> _withMovedFile<T>(
    CertificateFile staged,
    Future<T> Function(CertificateFile stored) commit,
  ) async {
    final stored = CertificateFile(
      relativePath: FileStore.attachmentPathOf(staged.relativePath),
      name: staged.name,
      kind: staged.kind,
      sizeBytes: staged.sizeBytes,
    );
    await _records.listForCleanup(stored.relativePath);
    var isMoved = false;
    try {
      await _files.move(staged.relativePath, stored.relativePath);
      isMoved = true;
      return await commit(stored);
    } catch (_) {
      await _restoreStaged(staged, stored, isMoved: isMoved);
      rethrow;
    }
  }

  /// Best effort: the change is stored, and what stays behind is still listed
  /// and goes at the next start.
  Future<void> _removeReplaced(String relativePath) async {
    try {
      await _files.delete(relativePath);
      await _records.unlistFromCleanup(relativePath);
    } on Exception {
      // Left for the next start.
    }
  }

  /// Puts the file back so the form can save again. Best effort: the failure
  /// that brought us here is the one worth reporting.
  Future<void> _restoreStaged(
    CertificateFile staged,
    CertificateFile stored, {
    required bool isMoved,
  }) async {
    try {
      if (isMoved) {
        await _files.move(stored.relativePath, staged.relativePath);
      }
      await _records.unlistFromCleanup(stored.relativePath);
    } on Exception {
      // Whatever stayed behind is still listed and goes at the next start.
    }
  }

  FailureKind _failureKindOf(Object exception) {
    if (exception is MissingCertificate) return FailureKind.notFound;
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
