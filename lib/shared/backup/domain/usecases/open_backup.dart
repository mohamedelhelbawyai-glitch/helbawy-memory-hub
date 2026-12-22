import '../../../../core/result.dart';
import '../entities/backup_session.dart';
import '../repositories/backup_repository.dart';

final class OpenBackup {
  const OpenBackup(this._backup);

  final BackupRepository _backup;

  Future<Result<BackupSession>> call(String path, String password) =>
      _backup.open(path, password);
}
