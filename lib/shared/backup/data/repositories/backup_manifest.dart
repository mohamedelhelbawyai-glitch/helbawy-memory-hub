import '../../../entry_catalog/domain/entities/entry_type.dart';
import '../codec/backup_exceptions.dart';

/// The table names of a manifest, and what a backup may carry of each.
abstract final class BackupManifest {
  static const format = 1;

  static const certificates = 'certificates';
  static const certificateTags = 'certificate_tags';
  static const certificateFiles = 'certificate_files';
  static const notes = 'notes';
  static const noteTags = 'note_tags';
  static const goals = 'goals';
  static const goalMilestones = 'goal_milestones';
  static const goalTags = 'goal_tags';

  /// Only these columns are ever read back, so a backup cannot set an id,
  /// the delete marker or anything the app does not store.
  static const certificateColumns = [
    'title',
    'issuer',
    'issue_date',
    'expiry_date',
    'credential_id',
    'verification_link',
    'description',
    'is_favorite',
    'created_at',
    'updated_at',
  ];
  static const noteColumns = [
    'title',
    'body',
    'note_type',
    'is_favorite',
    'created_at',
    'updated_at',
  ];
  static const goalColumns = [
    'title',
    'why_it_matters',
    'area',
    'target_date',
    'status',
    'progress',
    'completed_at',
    'is_favorite',
    'created_at',
    'updated_at',
  ];

  static String tableOf(EntryType type) => switch (type) {
    EntryType.certificate => certificates,
    EntryType.note => notes,
    EntryType.goal => goals,
  };

  /// The rows of [table]; empty when the backup has none.
  static List<Map<String, Object?>> rows(
    Map<String, Object?> manifest,
    String table,
  ) {
    final value = manifest[table];
    if (value == null) return const [];
    if (value is! List) throw const NotABackupException();
    return [
      for (final row in value)
        row is Map<String, Object?> ? row : throw const NotABackupException(),
    ];
  }

  /// Checks the shape of [manifest]. A newer schema is
  /// [NewerBackupException]; anything else wrong is [NotABackupException].
  static void validate(
    Map<String, Object?> manifest, {
    required int appSchemaVersion,
  }) {
    if (manifest['format'] != format) throw const NotABackupException();
    final schema = manifest['schemaVersion'];
    if (schema is! int || schema < 1) throw const NotABackupException();
    if (schema > appSchemaVersion) throw NewerBackupException(schema);
    for (final table in [
      certificates,
      certificateTags,
      certificateFiles,
      notes,
      noteTags,
      goals,
      goalMilestones,
      goalTags,
    ]) {
      rows(manifest, table);
    }
    for (final row in rows(manifest, certificateFiles)) {
      if (!isSafeAttachmentPath(row['relative_path'])) {
        throw const NotABackupException();
      }
    }
  }

  /// A relative path inside `attachments/`, with no way out of it.
  static bool isSafeAttachmentPath(Object? path) =>
      path is String &&
      path.startsWith('attachments/') &&
      !path.startsWith('/') &&
      !path.contains('\\') &&
      !path.split('/').any((part) => part == '..' || part.isEmpty);
}
