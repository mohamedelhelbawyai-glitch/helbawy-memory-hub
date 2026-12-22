import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/file_store_handler.dart';
import 'package:my_hub/shared/backup/data/repositories/backup_restore_engine.dart';
import 'package:my_hub/shared/backup/data/repositories/staged_backup.dart';
import 'package:my_hub/shared/backup/domain/entities/restore_mode.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/local_data/domain/data_changes.dart';

import '../../../../support/temp_storage.dart';

/// Fails the n-th attachment move, as a full or broken disk would.
class _BreakingFiles extends FileStore {
  _BreakingFiles(TempStorage storage, {required this.failOnMove})
    : super(
        supportDirectory: () async => storage.support,
        transientDirectory: () async => storage.transient,
      );

  final int failOnMove;
  int moves = 0;

  @override
  Future<void> move(String from, String to) async {
    if (++moves == failOnMove) throw const FileSystemException('disk full');
    return super.move(from, to);
  }
}

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late DataChanges bus;
  late BackupRestoreEngine engine;
  var changes = 0;

  BackupRestoreEngine engineWith(FileStore files) => BackupRestoreEngine(
    database,
    files,
    StartupCleanup(files, database),
    bus,
  );

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    bus = DataChanges();
    changes = 0;
    bus.changes.listen((_) => changes++);
    engine = engineWith(storage.files);
  });

  Future<List<Map<String, Object?>>> rows(String table) async =>
      (await database.open()).query(table, orderBy: 'rowid');

  Future<int> addNote(String title, {int created = 1000, int? deleted}) async =>
      (await database.open()).insert('notes', {
        'title': title,
        'body': 'on device',
        'note_type': 'idea',
        'created_at': created,
        'updated_at': created,
        'deleted_at': deleted,
      });

  Future<void> addDeviceCertificate() async {
    final db = await database.open();
    final id = await db.insert('certificates', {
      'title': 'Device cert',
      'issuer': 'A',
      'issue_date': '2025-01-01',
      'created_at': 5,
      'updated_at': 5,
    });
    storage.write('attachments/old/device.pdf', 'old file');
    await db.insert('certificate_files', {
      'certificate_id': id,
      'relative_path': 'attachments/old/device.pdf',
      'name': 'device.pdf',
      'kind': 'pdf',
      'size_bytes': 8,
    });
  }

  /// A backup with one certificate (with a file and tags), two notes and one
  /// goal (with milestones and tags).
  StagedBackup backup({
    Map<String, Object?>? more,
    int schema = 4,
    bool withFavorite = true,
  }) {
    storage.write('staging/s1/cert.pdf', 'backup file');
    return StagedBackup(
      manifest: {
        'format': 1,
        'schemaVersion': schema,
        'certificates': [
          {
            'id': 10,
            'title': 'Cloud',
            'issuer': 'Academy',
            'issue_date': '2025-03-14',
            'created_at': 1000,
            'updated_at': 2000,
            if (withFavorite) 'is_favorite': 1,
          },
        ],
        'certificate_tags': [
          {'certificate_id': 10, 'position': 0, 'label': 'aws'},
        ],
        'certificate_files': [
          {
            'certificate_id': 10,
            'relative_path': 'attachments/orig/cert.pdf',
            'name': 'cert.pdf',
            'kind': 'pdf',
            'size_bytes': 11,
          },
        ],
        'notes': [
          {
            'id': 20,
            'title': 'Idea',
            'body': 'B',
            'note_type': 'idea',
            'is_favorite': 1,
            'created_at': 1000,
            'updated_at': 3000,
          },
          {
            'id': 21,
            'title': 'Second',
            'body': '',
            'note_type': 'work',
            'created_at': 1001,
            'updated_at': 3001,
          },
        ],
        'note_tags': [
          {'note_id': 20, 'position': 0, 'label': 'work'},
          {'note_id': 21, 'position': 0, 'label': 'x'},
        ],
        'goals': [
          {
            'id': 30,
            'title': 'Read',
            'status': 'planned',
            'progress': 0,
            'created_at': 1000,
            'updated_at': 4000,
          },
        ],
        'goal_milestones': [
          {'goal_id': 30, 'position': 0, 'title': 'Step 1', 'is_done': 1},
          {'goal_id': 30, 'position': 1, 'title': 'Step 2', 'is_done': 0},
        ],
        'goal_tags': [
          {'goal_id': 30, 'position': 0, 'label': 'books'},
        ],
        ...?more,
      },
      stagedFiles: {'attachments/orig/cert.pdf': 'staging/s1/cert.pdf'},
    );
  }

  group('Replace all data', () {
    test('uses exactly the backup, with new ids and every child', () async {
      await addNote('Old note');
      await addDeviceCertificate();

      final summary = await engine.apply(backup(), const ReplaceAll());

      expect((await rows('notes')).map((r) => r['title']), ['Idea', 'Second']);
      expect((await rows('certificates')).map((r) => r['title']), ['Cloud']);
      expect((await rows('goals')).single['title'], 'Read');
      expect((await rows('note_tags')).map((r) => r['label']), ['work', 'x']);
      expect((await rows('certificate_tags')).single['label'], 'aws');
      expect(
        (await rows('goal_milestones')).map((r) => (r['title'], r['is_done'])),
        [('Step 1', 1), ('Step 2', 0)],
      );
      expect((await rows('goal_tags')).single['label'], 'books');
      expect(summary.restored, {
        EntryType.certificate: 1,
        EntryType.note: 2,
        EntryType.goal: 1,
      });
      expect(summary.skippedTotal, 0);
      expect(summary.attachments, 1);
    });

    test('every child points at the new id of its own entry', () async {
      await engine.apply(backup(), const ReplaceAll());

      final notes = await rows('notes');
      final tags = await rows('note_tags');
      final idea = notes.firstWhere((n) => n['title'] == 'Idea')['id'];
      expect(tags.firstWhere((t) => t['label'] == 'work')['note_id'], idea);
      final goal = (await rows('goals')).single['id'];
      expect(
        (await rows('goal_milestones')).every((m) => m['goal_id'] == goal),
        isTrue,
      );
    });

    test(
      'the attachment is moved to a new place and its row follows',
      () async {
        await engine.apply(backup(), const ReplaceAll());

        final file = (await rows('certificate_files')).single;
        final path = file['relative_path']! as String;
        expect(path, isNot('attachments/orig/cert.pdf'));
        expect(path, startsWith('attachments/'));
        expect(
          File('${storage.support.path}/hub/$path').readAsStringSync(),
          'backup file',
        );
        expect(storage.hubFile('staging/s1/cert.pdf').existsSync(), isFalse);
        expect(file['name'], 'cert.pdf');
        expect(file['size_bytes'], 11);
      },
    );

    test(
      'the old attachments and Recently Deleted entries are erased',
      () async {
        await addDeviceCertificate();
        await addNote('Deleted', deleted: 99);

        await engine.apply(backup(), const ReplaceAll());

        expect(
          storage.hubFile('attachments/old/device.pdf').existsSync(),
          isFalse,
        );
        expect(
          (await rows('notes')).map((r) => r['title']),
          isNot(contains('Deleted')),
        );
        expect(await rows('file_cleanup'), isEmpty);
      },
    );

    test(
      'unsaved note drafts are cleared with the notes they point at',
      () async {
        final db = await database.open();
        final note = await addNote('Old note');
        await db.insert('note_drafts', {
          'draft_key': 'edit:$note',
          'note_id': note,
          'title': 'x',
          'body': '',
          'note_type': 'idea',
          'tags_json': '[]',
          'updated_at': 1,
        });
        await db.insert('note_drafts', {
          'draft_key': 'new',
          'title': 'y',
          'body': '',
          'note_type': 'idea',
          'tags_json': '[]',
          'updated_at': 1,
        });

        await engine.apply(backup(), const ReplaceAll());

        expect(await rows('note_drafts'), isEmpty);
      },
    );

    test('tells the lists to reload, once', () async {
      await engine.apply(backup(), const ReplaceAll());
      await Future<void>.delayed(Duration.zero);

      expect(changes, 1);
    });

    test(
      'restores the creation and update times and the favorite flag',
      () async {
        await engine.apply(backup(), const ReplaceAll());

        final idea = (await rows('notes'))
            .firstWhere((n) => n['title'] == 'Idea');
        expect(idea['created_at'], 1000);
        expect(idea['updated_at'], 3000);
        expect(idea['is_favorite'], 1);
        expect((await rows('certificates')).single['is_favorite'], 1);
      },
    );
  });

  group('Merge', () {
    test('keeps everything on the device and adds the backup', () async {
      await addNote('Old note', created: 7);
      await addDeviceCertificate();

      final summary = await engine.apply(backup(), const MergeEntries());

      expect((await rows('notes')).map((r) => r['title']), [
        'Old note',
        'Idea',
        'Second',
      ]);
      expect((await rows('certificates')).map((r) => r['title']), [
        'Device cert',
        'Cloud',
      ]);
      expect(
        storage.hubFile('attachments/old/device.pdf').existsSync(),
        isTrue,
      );
      expect(summary.restored[EntryType.note], 2);
      expect(summary.skippedTotal, 0);
    });

    test(
      'skips an entry with the same type, title and creation time',
      () async {
        await addNote('IDEA', created: 1000);
        await addNote('Idea', created: 5);

        final summary = await engine.apply(backup(), const MergeEntries());

        expect((await rows('notes')).map((r) => r['title']), [
          'IDEA',
          'Idea',
          'Second',
        ]);
        expect(summary.restored[EntryType.note], 1);
        expect(summary.skipped[EntryType.note], 1);
        expect(summary.skippedTotal, 1);
      },
    );

    test(
      'a skipped certificate brings neither its file nor its tags',
      () async {
        final db = await database.open();
        await db.insert('certificates', {
          'title': 'cloud',
          'issuer': 'X',
          'issue_date': '2020-01-01',
          'created_at': 1000,
          'updated_at': 1000,
        });

        final summary = await engine.apply(backup(), const MergeEntries());

        expect(await rows('certificates'), hasLength(1));
        expect(await rows('certificate_files'), isEmpty);
        expect(await rows('certificate_tags'), isEmpty);
        expect(summary.attachments, 0);
        expect(summary.skipped[EntryType.certificate], 1);
      },
    );

    test('an entry in Recently Deleted also counts as already there', () async {
      await addNote('Idea', created: 1000, deleted: 50);

      final summary = await engine.apply(backup(), const MergeEntries());

      expect(summary.skipped[EntryType.note], 1);
    });

    test(
      'merging the same backup twice adds nothing the second time',
      () async {
        await engine.apply(backup(), const MergeEntries());
        final second = await engine.apply(backup(), const MergeEntries());

        expect(second.restoredTotal, 0);
        expect(second.skippedTotal, 4);
        expect(await rows('notes'), hasLength(2));
      },
    );
  });

  test('a backup of an older schema restores with default favorites', () async {
    await engine.apply(
      backup(schema: 3, withFavorite: false),
      const ReplaceAll(),
    );

    expect((await rows('certificates')).single['is_favorite'], 0);
  });

  test(
    'a backup cannot set ids, the delete marker or unknown columns',
    () async {
      final hostile = backup(
        more: {
          'notes': [
            {
              'id': 999,
              'title': 'Hostile',
              'body': '',
              'note_type': 'idea',
              'created_at': 1,
              'updated_at': 1,
              'deleted_at': 5,
              'evil': 'x',
            },
          ],
          'note_tags': <Object>[],
        },
      );

      await engine.apply(hostile, const ReplaceAll());

      final note = (await rows('notes')).single;
      expect(note['id'], isNot(999));
      expect(note['deleted_at'], isNull);
    },
  );

  group('a failure changes nothing', () {
    Future<Map<String, int>> counts() async => {
      for (final table in [
        'certificates',
        'certificate_files',
        'notes',
        'note_tags',
        'goals',
        'goal_milestones',
        'file_cleanup',
      ])
        table: (await rows(table)).length,
    };

    Future<void> expectUntouched(
      Future<void> Function() action,
      Map<String, int> before,
    ) async {
      await expectLater(action(), throwsA(anything));
      expect(await counts(), before);
      expect(
        storage.hubFile('attachments/old/device.pdf').existsSync(),
        isTrue,
      );
      expect(
        Directory('${storage.support.path}/hub/attachments')
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => f.path.split('/').last),
        ['device.pdf'],
      );
    }

    test('a value the database refuses, at the very last table', () async {
      await addNote('Old note');
      await addDeviceCertificate();
      final before = await counts();
      final broken = backup(
        more: {
          'goals': [
            {
              'id': 30,
              'title': 'Read',
              'status': 'bogus',
              'progress': 0,
              'created_at': 1,
              'updated_at': 1,
            },
          ],
        },
      );

      await expectUntouched(
        () => engine.apply(broken, const ReplaceAll()),
        before,
      );
    });

    test('the same failure while merging also changes nothing', () async {
      await addDeviceCertificate();
      final before = await counts();
      final broken = backup(
        more: {
          'goals': [
            {
              'id': 30,
              'title': 'Read',
              'status': 'bogus',
              'progress': 0,
              'created_at': 1,
              'updated_at': 1,
            },
          ],
        },
      );

      await expectUntouched(
        () => engine.apply(broken, const MergeEntries()),
        before,
      );
    });

    test('a value of a kind the app never stores', () async {
      await addDeviceCertificate();
      final before = await counts();
      final broken = backup(
        more: {
          'notes': [
            {
              'id': 20,
              'title': ['not', 'text'],
              'body': '',
              'note_type': 'idea',
              'created_at': 1,
              'updated_at': 1,
            },
          ],
        },
      );

      await expectUntouched(
        () => engine.apply(broken, const ReplaceAll()),
        before,
      );
    });

    test('the second attachment cannot be moved', () async {
      await addDeviceCertificate();
      final before = await counts();
      storage.write('staging/s1/two.pdf', 'second');
      final twoFiles = StagedBackup(
        manifest: {
          ...backup().manifest,
          'certificates': [
            {
              'id': 10,
              'title': 'A',
              'issuer': 'x',
              'issue_date': '2025-01-01',
              'created_at': 1,
              'updated_at': 1,
            },
            {
              'id': 11,
              'title': 'B',
              'issuer': 'x',
              'issue_date': '2025-01-01',
              'created_at': 2,
              'updated_at': 2,
            },
          ],
          'certificate_files': [
            {
              'certificate_id': 10,
              'relative_path': 'attachments/o/1.pdf',
              'name': '1.pdf',
              'kind': 'pdf',
              'size_bytes': 1,
            },
            {
              'certificate_id': 11,
              'relative_path': 'attachments/o/2.pdf',
              'name': '2.pdf',
              'kind': 'pdf',
              'size_bytes': 1,
            },
          ],
        },
        stagedFiles: {
          'attachments/o/1.pdf': 'staging/s1/cert.pdf',
          'attachments/o/2.pdf': 'staging/s1/two.pdf',
        },
      );

      await expectUntouched(
        () =>
            engineWith(_BreakingFiles(storage, failOnMove: 2))
                .apply(twoFiles, const ReplaceAll()),
        before,
      );
    });

    test('an attachment the backup lists but does not hold', () async {
      await addDeviceCertificate();
      final before = await counts();
      final missing = StagedBackup(
        manifest: backup().manifest,
        stagedFiles: const {},
      );

      await expectUntouched(
        () => engine.apply(missing, const ReplaceAll()),
        before,
      );
    });

    test('nothing is announced after a failure', () async {
      final broken = backup(
        more: {
          'goals': [
            {
              'id': 30,
              'title': 'Read',
              'status': 'bogus',
              'progress': 0,
              'created_at': 1,
              'updated_at': 1,
            },
          ],
        },
      );

      await expectLater(
        engine.apply(broken, const ReplaceAll()),
        throwsA(anything),
      );
      await Future<void>.delayed(Duration.zero);

      expect(changes, 0);
    });
  });

  test('an empty backup replaces everything with nothing', () async {
    await addNote('Old note');
    final empty = StagedBackup(
      manifest: {'format': 1, 'schemaVersion': 4},
      stagedFiles: const {},
    );

    final summary = await engine.apply(empty, const ReplaceAll());

    expect(await rows('notes'), isEmpty);
    expect(summary.restoredTotal, 0);
    expect(summary.attachments, 0);
  });
}
