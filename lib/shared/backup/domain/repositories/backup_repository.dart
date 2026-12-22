import '../../../../core/result.dart';
import '../entities/backup_session.dart';
import '../entities/backup_summary.dart';
import '../entities/restore_mode.dart';

abstract interface class BackupRepository {
  /// Writes one encrypted file with all entries and attachments and completes
  /// with its path. The file waits in transient storage for the share sheet.
  Future<Result<String>> export(String password);

  /// Reads and decrypts the backup at [path] without changing anything on the
  /// device. Fails with `backupNotABackup`, `backupFromNewerVersion`,
  /// `backupWrongPasswordOrDamaged` or `backupFailed`.
  Future<Result<BackupSession>> open(String path, String password);

  /// Restores in one step: it happens completely, or the device keeps exactly
  /// what it had (D22).
  Future<Result<BackupSummary>> apply(BackupSession session, RestoreMode mode);

  /// Deletes what [open] left behind. Safe to call twice.
  Future<void> discard(BackupSession session);
}
