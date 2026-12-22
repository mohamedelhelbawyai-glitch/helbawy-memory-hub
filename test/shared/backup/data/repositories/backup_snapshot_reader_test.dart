import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/backup/data/repositories/backup_manifest.dart';
import 'package:my_hub/shared/backup/data/repositories/backup_snapshot_reader.dart';

import '../../../../support/temp_storage.dart';

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late BackupSnapshotReader reader;

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    reader = BackupSnapshotReader(database, storage.files);
  });

  final now = DateTime(2026, 12, 14, 10);

  Future<BackupSnapshot> snapshot() => reader.read(now: now, schemaVersion: 4);

  Future<int> addCertificate({
    String title = 'Cloud',
    int? deleted,
    String? file,
    String content = 'pdf-bytes',
    List<String> tags = const [],
  }) async {
    final db = await database.open();
    final id = await db.insert('certificates', {
      'title': title,
      'issuer': 'Academy',
      'issue_date': '2025-03-14',
      'created_at': 1000,
      'updated_at': 2000,
      'is_favorite': 1,
      'deleted_at': deleted,
    });
    for (final (position, tag) in tags.indexed) {
      await db.insert('certificate_tags', {
        'certificate_id': id,
        'position': position,
        'label': tag,
      });
    }
    if (file != null) {
      await db.insert('certificate_files', {
        'certificate_id': id,
        'relative_path': file,
        'name': 'a.pdf',
        'kind': 'pdf',
        'size_bytes': 999,
      });
      if (content.isNotEmpty) storage.write(file, content);
    }
    return id;
  }

  test('an empty database gives an empty manifest of the right kind', () async {
    final result = await snapshot();

    expect(result.manifest['format'], 1);
    expect(result.manifest['schemaVersion'], 4);
    expect(result.manifest['createdAt'], now.millisecondsSinceEpoch);
    for (final table in [
      BackupManifest.certificates,
      BackupManifest.notes,
      BackupManifest.goals,
    ]) {
      expect(result.manifest[table], isEmpty);
    }
    expect(result.attachments, isEmpty);
  });

  test('holds current entries of every type with their children', () async {
    final db = await database.open();
    final certificate = await addCertificate(
      file: 'attachments/x/a.pdf',
      tags: ['aws', 'cloud'],
    );
    final note = await db.insert('notes', {
      'title': 'Idea',
      'body': 'B',
      'note_type': 'idea',
      'created_at': 1,
      'updated_at': 2,
    });
    await db.insert('note_tags', {
      'note_id': note,
      'position': 0,
      'label': 'x',
    });
    final goal = await db.insert('goals', {
      'title': 'Read',
      'status': 'planned',
      'progress': 0,
      'created_at': 1,
      'updated_at': 2,
    });
    await db.insert('goal_milestones', {
      'goal_id': goal,
      'position': 0,
      'title': 'S',
      'is_done': 1,
    });
    await db.insert('goal_tags', {
      'goal_id': goal,
      'position': 0,
      'label': 'g',
    });

    final manifest = (await snapshot()).manifest;

    expect(
      BackupManifest.rows(manifest, 'certificates').single['id'],
      certificate,
    );
    expect(
      BackupManifest.rows(manifest, 'certificates').single['is_favorite'],
      1,
    );
    expect(
      BackupManifest.rows(manifest, 'certificate_tags').map((r) => r['label']),
      ['aws', 'cloud'],
    );
    expect(
      BackupManifest.rows(
        manifest,
        'certificate_files',
      ).single['relative_path'],
      'attachments/x/a.pdf',
    );
    expect(BackupManifest.rows(manifest, 'notes').single['title'], 'Idea');
    expect(BackupManifest.rows(manifest, 'note_tags').single['label'], 'x');
    expect(BackupManifest.rows(manifest, 'goals').single['title'], 'Read');
    expect(
      BackupManifest.rows(manifest, 'goal_milestones').single['is_done'],
      1,
    );
    expect(BackupManifest.rows(manifest, 'goal_tags').single['label'], 'g');
  });

  test('entries in Recently Deleted and their children are left out', () async {
    final db = await database.open();
    await addCertificate(
      title: 'Gone',
      deleted: 5000,
      file: 'attachments/g/g.pdf',
      tags: ['t'],
    );
    final keptId = await addCertificate(title: 'Kept');
    await db.insert('notes', {
      'title': 'Gone note',
      'body': '',
      'note_type': 'idea',
      'created_at': 1,
      'updated_at': 1,
      'deleted_at': 5000,
    });

    final result = await snapshot();

    expect(
      BackupManifest.rows(result.manifest, 'certificates').map((r) => r['id']),
      [keptId],
    );
    expect(BackupManifest.rows(result.manifest, 'certificate_tags'), isEmpty);
    expect(BackupManifest.rows(result.manifest, 'certificate_files'), isEmpty);
    expect(BackupManifest.rows(result.manifest, 'notes'), isEmpty);
    expect(result.attachments, isEmpty);
  });

  test('the manifest never carries the delete marker or drafts', () async {
    await addCertificate();

    final row = BackupManifest.rows(
      (await snapshot()).manifest,
      'certificates',
    ).single;

    expect(row.containsKey('deleted_at'), isFalse);
    expect((await snapshot()).manifest.keys, isNot(contains('note_drafts')));
  });

  test('attachments list their real size, not the stored one', () async {
    await addCertificate(file: 'attachments/x/a.pdf', content: '12345');

    final result = await snapshot();

    expect(result.attachments.single.relativePath, 'attachments/x/a.pdf');
    expect(result.attachments.single.size, 5);
    expect(
      BackupManifest.rows(
        result.manifest,
        'certificate_files',
      ).single['size_bytes'],
      5,
    );
  });

  test('a file that is gone leaves its row out and is counted', () async {
    await addCertificate(file: 'attachments/x/a.pdf', content: '');

    final result = await snapshot();

    expect(result.attachments, isEmpty);
    expect(BackupManifest.rows(result.manifest, 'certificate_files'), isEmpty);
    expect(result.missingAttachments, 1);
  });

  group('manifest validation', () {
    Map<String, Object?> manifest([Map<String, Object?> more = const {}]) => {
      'format': 1,
      'schemaVersion': 4,
      ...more,
    };

    test('accepts a well formed manifest, with missing tables as empty', () {
      expect(
        () => BackupManifest.validate(manifest(), appSchemaVersion: 4),
        returnsNormally,
      );
    });

    test('accepts an older schema', () {
      expect(
        () => BackupManifest.validate({
          ...manifest(),
          'schemaVersion': 3,
        }, appSchemaVersion: 4),
        returnsNormally,
      );
    });

    test('a newer schema is reported as newer', () {
      expect(
        () => BackupManifest.validate({
          ...manifest(),
          'schemaVersion': 5,
        }, appSchemaVersion: 4),
        throwsA(anything),
      );
    });

    test('rejects a wrong format, a missing schema and malformed tables', () {
      for (final bad in [
        {'format': 2, 'schemaVersion': 4},
        {'format': 1},
        {'format': 1, 'schemaVersion': 'x'},
        manifest({'notes': 'nope'}),
        manifest({
          'notes': [1, 2],
        }),
      ]) {
        expect(
          () => BackupManifest.validate(bad, appSchemaVersion: 4),
          throwsA(anything),
          reason: '$bad',
        );
      }
    });

    test('rejects attachment paths that leave the attachments folder', () {
      for (final path in [
        '/etc/passwd',
        'attachments/../x',
        'other/x',
        'attachments//x',
        'attachments\\x',
        '',
        null,
        5,
      ]) {
        expect(
          BackupManifest.isSafeAttachmentPath(path),
          isFalse,
          reason: '$path',
        );
        expect(
          () => BackupManifest.validate(
            manifest({
              'certificate_files': [
                {'relative_path': path},
              ],
            }),
            appSchemaVersion: 4,
          ),
          throwsA(anything),
        );
      }
      expect(
        BackupManifest.isSafeAttachmentPath('attachments/t/a b.pdf'),
        isTrue,
      );
    });
  });
}
