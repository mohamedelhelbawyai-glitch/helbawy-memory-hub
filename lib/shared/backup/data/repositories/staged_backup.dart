import '../../../entry_catalog/domain/entities/entry_type.dart';
import '../../domain/entities/backup_session.dart';
import 'backup_manifest.dart';

/// A backup that was decrypted into staging: its manifest in memory and each
/// attachment as a file under `staging/`.
final class StagedBackup implements BackupSession {
  StagedBackup({required this.manifest, required this.stagedFiles});

  final Map<String, Object?> manifest;

  /// The path an attachment had in the backup, to where it was staged.
  final Map<String, String> stagedFiles;

  @override
  Map<EntryType, int> get entryCounts => {
    for (final type in EntryType.values)
      type: BackupManifest.rows(manifest, BackupManifest.tableOf(type)).length,
  };

  @override
  int get attachmentCount => stagedFiles.length;
}
