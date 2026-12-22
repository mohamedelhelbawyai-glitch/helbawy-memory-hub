import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../handlers/database/app_database.dart';
import '../../../../handlers/database/app_schema.dart';
import '../../../../handlers/file_store_handler.dart';
import '../../../local_data/data/repositories/startup_cleanup.dart';
import '../../../local_data/domain/data_changes.dart';
import '../../domain/entities/backup_session.dart';
import '../../domain/entities/backup_summary.dart';
import '../../domain/entities/restore_mode.dart';
import '../../domain/repositories/backup_repository.dart';
import '../codec/backup_archive.dart';
import '../codec/backup_cipher.dart';
import '../codec/backup_exceptions.dart';
import '../codec/backup_reader.dart';
import '../codec/backup_writer.dart';
import 'backup_manifest.dart';
import 'backup_restore_engine.dart';
import 'backup_snapshot_reader.dart';
import 'staged_backup.dart';

final class BackupRepositoryImpl implements BackupRepository {
  BackupRepositoryImpl(
    AppDatabase database,
    this._files,
    this._cleanup,
    DataChanges changes,
    this._now, {
    this._cipher = const BackupCipher(),
  }) : _snapshot = BackupSnapshotReader(database, _files),
       _engine = BackupRestoreEngine(database, _files, _cleanup, changes);

  /// `ENOSPC` and `SQLITE_FULL`.
  static const _noSpaceError = 28;
  static const _databaseFullError = 13;

  final FileStore _files;
  final StartupCleanup _cleanup;
  final Clock _now;
  final BackupCipher _cipher;
  final BackupSnapshotReader _snapshot;
  final BackupRestoreEngine _engine;

  @override
  Future<Result<String>> export(String password) => _guarded(() async {
    await _cleanup.run();
    // An earlier export that was never shared is not needed any more.
    await _files.clearTransient();
    final now = _now();
    final snapshot = await _snapshot.read(
      now: now,
      schemaVersion: appMigrations.length,
    );
    final target = await _files.newTransientFile(_fileNameOf(now));
    BackupWriter? writer;
    try {
      writer = await BackupWriter.create(target, password, cipher: _cipher);
      final archive = BackupArchiveWriter(writer);
      await archive.writeManifest(snapshot.manifest);
      for (final attachment in snapshot.attachments) {
        final file = await _files.file(attachment.relativePath);
        await archive.writeFile(
          attachment.relativePath,
          attachment.size,
          file.openRead(),
        );
      }
      await writer.close();
    } catch (_) {
      await writer?.abort();
      await _deleteQuietly(target);
      rethrow;
    }
    return target.path;
  });

  @override
  Future<Result<BackupSession>> open(
    String path,
    String password,
  ) => _guarded(() async {
    // The startup cleanup clears staging, so it runs before anything is
    // staged here.
    await _cleanup.run();
    final staged = <String, String>{};
    BackupReader? reader;
    try {
      reader = await BackupReader.open(File(path), password, cipher: _cipher);
      final archive = BackupArchiveReader(reader);
      final manifest = await archive.readManifest();
      BackupManifest.validate(manifest, appSchemaVersion: appMigrations.length);
      while (await archive.hasMoreFiles) {
        await archive.readFile((originalPath, size) async {
          if (!BackupManifest.isSafeAttachmentPath(originalPath)) {
            throw const NotABackupException();
          }
          final relative = _files.newStagingPath(p.basename(originalPath));
          staged[originalPath] = relative;
          final target = await _files.file(relative);
          await target.parent.create(recursive: true);
          return target;
        });
      }
      _requireEveryListedFile(manifest, staged);
      return StagedBackup(manifest: manifest, stagedFiles: staged);
    } catch (_) {
      await _deleteStaged(staged.values);
      rethrow;
    } finally {
      await reader?.close();
    }
  });

  @override
  Future<Result<BackupSummary>> apply(
    BackupSession session,
    RestoreMode mode,
  ) => _guarded(() => _engine.apply(session as StagedBackup, mode));

  @override
  Future<void> discard(BackupSession session) async {
    if (session is StagedBackup) {
      await _deleteStaged(session.stagedFiles.values);
    }
  }

  void _requireEveryListedFile(
    Map<String, Object?> manifest,
    Map<String, String> staged,
  ) {
    for (final row in BackupManifest.rows(
      manifest,
      BackupManifest.certificateFiles,
    )) {
      if (!staged.containsKey(row['relative_path'])) {
        throw const NotABackupException();
      }
    }
  }

  Future<void> _deleteStaged(Iterable<String> paths) async {
    for (final path in paths) {
      try {
        await _files.delete(path);
      } on Exception {
        // Staging is cleared at the next start anyway.
      }
    }
  }

  Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on Exception {
      // The next export or start clears the transient folder.
    }
  }

  /// `my_hub_backup_2026-12-14.mhbackup`.
  String _fileNameOf(DateTime moment) {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'my_hub_backup_${moment.year}-${two(moment.month)}-${two(moment.day)}'
        '.mhbackup';
  }

  /// Turns what went wrong into a failure the owner can act on. The messages
  /// of these exceptions never hold the password.
  Future<Result<T>> _guarded<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (exception, stackTrace) {
      return Failed(
        Failure(
          _kindOf(exception),
          exception: exception,
          stackTrace: stackTrace,
        ),
      );
    }
  }

  FailureKind _kindOf(Object exception) => switch (exception) {
    NotABackupException() => FailureKind.backupNotABackup,
    NewerBackupException() => FailureKind.backupFromNewerVersion,
    WrongPasswordOrDamagedException() =>
      FailureKind.backupWrongPasswordOrDamaged,
    _ when _isOutOfStorage(exception) => FailureKind.storageFull,
    _ => FailureKind.backupFailed,
  };

  bool _isOutOfStorage(Object exception) => switch (exception) {
    FileSystemException(:final osError) => osError?.errorCode == _noSpaceError,
    DatabaseException() =>
      ((exception.getResultCode() ?? 0) & 0xff) == _databaseFullError,
    _ => false,
  };
}
