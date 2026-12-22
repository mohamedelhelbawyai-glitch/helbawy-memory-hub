import '../../../../core/result.dart';
import '../repositories/backup_sharing.dart';

final class ShareBackup {
  const ShareBackup(this._sharing);

  final BackupSharing _sharing;

  Future<Result<void>> call(String path) => _sharing.share(path);
}
