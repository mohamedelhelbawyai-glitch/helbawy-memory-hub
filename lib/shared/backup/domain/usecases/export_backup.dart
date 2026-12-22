import '../../../../core/result.dart';
import '../repositories/backup_repository.dart';

final class ExportBackup {
  const ExportBackup(this._backup);

  final BackupRepository _backup;

  Future<Result<String>> call(String password) => _backup.export(password);
}
