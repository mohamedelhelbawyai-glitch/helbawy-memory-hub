import 'package:share_plus/share_plus.dart';

import '../../../../core/result.dart';
import '../../domain/repositories/backup_sharing.dart';

typedef ShareAction = Future<ShareResult> Function(ShareParams params);

/// Offers the backup file to the system's share sheet, which can save it to
/// Files or send it to another app.
final class DeviceBackupSharing implements BackupSharing {
  const DeviceBackupSharing([this._share]);

  final ShareAction? _share;

  @override
  Future<Result<void>> share(String path) =>
      Result.guard(FailureKind.actionFailed, () async {
        final share = _share ?? SharePlus.instance.share;
        await share(ShareParams(files: [XFile(path)]));
      });
}
