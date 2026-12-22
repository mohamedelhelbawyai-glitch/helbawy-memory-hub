import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/local_data/data/repositories/local_data_repository_impl.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/local_data/domain/data_changes.dart';
import 'package:my_hub/shared/recycle_bin/data/repositories/deleted_entry_store.dart';
import 'package:my_hub/shared/recycle_bin/data/repositories/recycle_bin_impl.dart';
import 'package:my_hub/shared/recycle_bin/domain/entities/deleted_entry.dart';

import '../../../../support/temp_storage.dart';

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late DataChanges bus;
  late RecycleBinImpl bin;
  var changeCount = 0;

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    bus = DataChanges();
    changeCount = 0;
    bus.changes.listen((_) => changeCount++);
    bin = RecycleBinImpl(
      DeletedEntryStore(database),
      StartupCleanup(storage.files, database),
      bus,
    );
  });

  Future<int> addCertificate({
    String title = 'Cloud',
    int? deleted,
    String? file,
    List<String> tags = const [],
    int favorite = 0,
  }) async {
    final db = await database.open();
    final id = await db.insert('certificates', {
      'title': title,
      'issuer': 'Academy',
      'issue_date': '2025-03-14',
      'created_at': 1000,
      'updated_at': 2000,
      'deleted_at': deleted,
      'is_favorite': favorite,
    });
    for (final (position, tag) in tags.indexed) {
      await db.insert('certificate_tags', {
        'certificate_id': id,
        'position': position,
        'label': tag,
      });
    }
    if (file != null) {
      storage.write(file, 'pdf');
      await db.insert('certificate_files', {
        'certificate_id': id,
        'relative_path': file,
        'name': 'a.pdf',
        'kind': 'pdf',
        'size_bytes': 3,
      });
    }
    return id;
  }

  Future<int> addNote({String title = 'Idea', int? deleted}) async =>
      (await database.open()).insert('notes', {
        'title': title,
        'body': 'B',
        'note_type': 'idea',
        'is_favorite': 1,
        'created_at': 1000,
        'updated_at': 2000,
        'deleted_at': deleted,
      });

  Future<int> addGoal({String title = 'Read', int? deleted}) async {
    final db = await database.open();
    final id = await db.insert('goals', {
      'title': title,
      'status': 'planned',
      'progress': 0,
      'created_at': 1000,
      'updated_at': 2000,
      'deleted_at': deleted,
    });
    await db.insert('goal_milestones', {
      'goal_id': id,
      'position': 0,
      'title': 'Step',
    });
    await db.insert('goal_tags', {
      'goal_id': id,
      'position': 0,
      'label': 'books',
    });
    return id;
  }

  Future<List<DeletedEntry>> list() async => switch (await bin.list()) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.kind}'),
  };

  Future<int> count(String table) async =>
      (await (await database.open()).query(table)).length;

  test('lists deleted entries of all types, newest deleted first', () async {
    await addCertificate(title: 'Cloud', deleted: 3000);
    await addNote(title: 'Idea', deleted: 5000);
    await addGoal(title: 'Read', deleted: 4000);
    await addNote(title: 'Visible');

    final entries = await list();

    expect(entries.map((entry) => entry.title), ['Idea', 'Read', 'Cloud']);
    expect(entries.map((entry) => entry.ref.type), [
      EntryType.note,
      EntryType.goal,
      EntryType.certificate,
    ]);
    expect(entries.first.deletedAt, DateTime.fromMillisecondsSinceEpoch(5000));
  });

  test('restore clears only the delete marker', () async {
    final id = await addCertificate(
      deleted: 3000,
      file: 'attachments/x/a.pdf',
      tags: ['aws'],
      favorite: 1,
    );

    final result = await bin.restore(EntryRef(EntryType.certificate, id));

    expect(result, isA<Success<void>>());
    final db = await database.open();
    final row = (await db.query('certificates')).single;
    expect(row['deleted_at'], isNull);
    expect(row['title'], 'Cloud');
    expect(row['is_favorite'], 1);
    expect(row['created_at'], 1000);
    expect(row['updated_at'], 2000);
    expect(await count('certificate_tags'), 1);
    expect(await count('certificate_files'), 1);
    expect(storage.hubFile('attachments/x/a.pdf').existsSync(), isTrue);
    expect(changeCount, 1);
  });

  test('restore keeps goal milestones and tags', () async {
    final id = await addGoal(deleted: 3000);

    await bin.restore(EntryRef(EntryType.goal, id));

    expect(await count('goal_milestones'), 1);
    expect(await count('goal_tags'), 1);
    expect((await list()), isEmpty);
  });

  test('restoring an entry that is not deleted fails with notFound', () async {
    final id = await addNote();

    final result = await bin.restore(EntryRef(EntryType.note, id));

    expect(
      result,
      isA<Failed<void>>().having(
        (failed) => failed.failure.kind,
        'kind',
        FailureKind.notFound,
      ),
    );
    expect(changeCount, 0);
  });

  test('delete permanently erases the entry, its rows and its file', () async {
    final id = await addCertificate(
      deleted: 3000,
      file: 'attachments/x/a.pdf',
      tags: ['aws'],
    );
    final other = await addCertificate(title: 'Keep');

    final result = await bin.deletePermanently(
      EntryRef(EntryType.certificate, id),
    );

    expect(result, isA<Success<void>>());
    final db = await database.open();
    expect((await db.query('certificates')).single['id'], other);
    expect(await count('certificate_tags'), 0);
    expect(await count('certificate_files'), 0);
    expect(storage.hubFile('attachments/x/a.pdf').existsSync(), isFalse);
    expect(await count('file_cleanup'), 0);
    expect(changeCount, 1);
  });

  test('delete permanently erases goal milestones and tags too', () async {
    final id = await addGoal(deleted: 3000);

    await bin.deletePermanently(EntryRef(EntryType.goal, id));

    expect(await count('goals'), 0);
    expect(await count('goal_milestones'), 0);
    expect(await count('goal_tags'), 0);
  });

  test('never erases an entry that is not deleted', () async {
    final id = await addNote();

    final result = await bin.deletePermanently(EntryRef(EntryType.note, id));

    expect(result, isA<Failed<void>>());
    expect(await count('notes'), 1);
  });

  test(
    'Reset erases deleted entries and their files with everything',
    () async {
      await addCertificate(deleted: 3000, file: 'attachments/x/a.pdf');
      await addNote(deleted: 3000);
      final cleanup = StartupCleanup(storage.files, database);

      final result = await LocalDataRepositoryImpl(
        storage.files,
        database,
        cleanup,
      ).eraseAll();

      expect(result, isA<Success<void>>());
      expect(storage.databaseFile.existsSync(), isFalse);
      expect(storage.hubFile('attachments/x/a.pdf').existsSync(), isFalse);
    },
  );

  group('purge of entries deleted 30 days ago', () {
    final now = DateTime(2026, 12, 31, 12);
    final cutoff = now.subtract(DeletedEntry.retention);
    late DeletedEntryStore store;

    setUp(() => store = DeletedEntryStore(database));

    test(
      'erases exactly the entries deleted at or before the cutoff',
      () async {
        await addNote(title: 'Old', deleted: cutoff.millisecondsSinceEpoch);
        await addNote(
          title: 'Almost',
          deleted: cutoff.add(const Duration(hours: 1)).millisecondsSinceEpoch,
        );
        await addNote(title: 'Visible');

        final erased = await store.purgeOlderThan(cutoff);

        expect(erased, 1);
        final titles = (await (await database.open()).query('notes'))
            .map((row) => row['title']);
        expect(titles, unorderedEquals(['Almost', 'Visible']));
      },
    );

    test('erases every type with its children and lists files', () async {
      final old = cutoff.millisecondsSinceEpoch;
      await addCertificate(
        deleted: old,
        file: 'attachments/y/b.pdf',
        tags: ['t'],
      );
      await addGoal(deleted: old);
      await addNote(deleted: old);

      final erased = await store.purgeOlderThan(cutoff);

      expect(erased, 3);
      for (final table in [
        'certificates',
        'certificate_tags',
        'certificate_files',
        'goals',
        'goal_milestones',
        'goal_tags',
        'notes',
      ]) {
        expect(await count(table), 0, reason: table);
      }
      final listed = await (await database.open()).query('file_cleanup');
      expect(listed.single['relative_path'], 'attachments/y/b.pdf');
    });

    test('nothing to erase changes nothing', () async {
      await addNote();

      expect(await store.purgeOlderThan(cutoff), 0);
      expect(await count('notes'), 1);
    });
  });
}
