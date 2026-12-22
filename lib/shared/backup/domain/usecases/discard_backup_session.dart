import '../entities/backup_session.dart';
import '../repositories/backup_repository.dart';

final class DiscardBackupSession {
  const DiscardBackupSession(this._backup);

  final BackupRepository _backup;

  Future<void> call(BackupSession session) => _backup.discard(session);
}
