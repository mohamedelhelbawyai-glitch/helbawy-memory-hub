import '../../../../handlers/database/app_database.dart';
import '../../../../handlers/file_store_handler.dart';
import 'backup_manifest.dart';

/// An attachment that goes into the backup.
final class AttachmentSource {
  const AttachmentSource({required this.relativePath, required this.size});

  final String relativePath;
  final int size;
}

/// What a backup holds, read in one step.
final class BackupSnapshot {
  const BackupSnapshot({
    required this.manifest,
    required this.attachments,
    required this.missingAttachments,
  });

  final Map<String, Object?> manifest;
  final List<AttachmentSource> attachments;

  /// Files the database lists that are not on the device any more. Their
  /// rows are left out, so the certificate is saved without a file.
  final int missingAttachments;
}

/// Reads every current entry (not those in Recently Deleted), its tags,
/// milestones and files, in one transaction (D17).
class BackupSnapshotReader {
  BackupSnapshotReader(this._database, this._files);

  final AppDatabase _database;
  final FileStore _files;

  Future<BackupSnapshot> read({
    required DateTime now,
    required int schemaVersion,
  }) async {
    final db = await _database.open();
    return db.transaction((txn) async {
      const visibleCertificates =
          'SELECT id FROM certificates WHERE deleted_at IS NULL';
      const visibleNotes = 'SELECT id FROM notes WHERE deleted_at IS NULL';
      const visibleGoals = 'SELECT id FROM goals WHERE deleted_at IS NULL';
      final fileRows = await txn.rawQuery(
        'SELECT certificate_id, relative_path, name, kind, size_bytes '
        'FROM certificate_files WHERE certificate_id IN ($visibleCertificates)',
      );
      final present = <Map<String, Object?>>[];
      final attachments = <AttachmentSource>[];
      for (final row in fileRows) {
        final path = row['relative_path']! as String;
        final size = await _files.sizeOf(path);
        if (size == null) continue;
        present.add({...row, 'size_bytes': size});
        attachments.add(AttachmentSource(relativePath: path, size: size));
      }
      final manifest = <String, Object?>{
        'format': BackupManifest.format,
        'schemaVersion': schemaVersion,
        'createdAt': now.millisecondsSinceEpoch,
        BackupManifest.certificates: await txn.rawQuery(
          'SELECT id, ${BackupManifest.certificateColumns.join(', ')} '
          'FROM certificates WHERE deleted_at IS NULL ORDER BY id',
        ),
        BackupManifest.certificateTags: await txn.rawQuery(
          'SELECT certificate_id, position, label FROM certificate_tags '
          'WHERE certificate_id IN ($visibleCertificates) '
          'ORDER BY certificate_id, position',
        ),
        BackupManifest.certificateFiles: present,
        BackupManifest.notes: await txn.rawQuery(
          'SELECT id, ${BackupManifest.noteColumns.join(', ')} '
          'FROM notes WHERE deleted_at IS NULL ORDER BY id',
        ),
        BackupManifest.noteTags: await txn.rawQuery(
          'SELECT note_id, position, label FROM note_tags '
          'WHERE note_id IN ($visibleNotes) ORDER BY note_id, position',
        ),
        BackupManifest.goals: await txn.rawQuery(
          'SELECT id, ${BackupManifest.goalColumns.join(', ')} '
          'FROM goals WHERE deleted_at IS NULL ORDER BY id',
        ),
        BackupManifest.goalMilestones: await txn.rawQuery(
          'SELECT goal_id, position, title, is_done FROM goal_milestones '
          'WHERE goal_id IN ($visibleGoals) ORDER BY goal_id, position',
        ),
        BackupManifest.goalTags: await txn.rawQuery(
          'SELECT goal_id, position, label FROM goal_tags '
          'WHERE goal_id IN ($visibleGoals) ORDER BY goal_id, position',
        ),
      };
      return BackupSnapshot(
        manifest: manifest,
        attachments: attachments,
        missingAttachments: fileRows.length - present.length,
      );
    });
  }
}
