import '../../../../core/result.dart';
import '../entities/backup_session.dart';
import '../entities/backup_summary.dart';
import '../entities/restore_mode.dart';
import '../repositories/backup_repository.dart';

final class RestoreBackup {
  const RestoreBackup(this._backup);

  final BackupRepository _backup;

  Future<Result<BackupSummary>> call(BackupSession session, RestoreMode mode) =>
      _backup.apply(session, mode);
}
