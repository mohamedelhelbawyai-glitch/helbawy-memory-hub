import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/recycle_bin/data/repositories/deleted_entry_store.dart';

import '../../support/fakes.dart';
import '../../support/temp_storage.dart';

class _CountingStore extends DeletedEntryStore {
  _CountingStore(super.database, {this.fails = false});

  final bool fails;
  final cutoffs = <DateTime>[];

  @override
  Future<int> purgeOlderThan(DateTime cutoff) async {
    cutoffs.add(cutoff);
    if (fails) throw Exception('purge');
    return super.purgeOlderThan(cutoff);
  }
}

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late TestClock clock;

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    clock = TestClock()..now = DateTime(2026, 12, 31, 12);
  });

  StartupCleanup build(DeletedEntryStore store) => StartupCleanup(
    storage.files,
    database,
    deletedEntries: store,
    clock: clock.call,
  );

  Future<void> addNote(String title, DateTime? deleted) async =>
      (await database.open()).insert('notes', {
        'title': title,
        'body': 'B',
        'note_type': 'idea',
        'created_at': 1000,
        'updated_at': 1000,
        'deleted_at': deleted?.millisecondsSinceEpoch,
      });

  Future<List<Object?>> titles() async =>
      (await (await database.open()).query('notes'))
          .map((row) => row['title'])
          .toList();

  test('run erases entries deleted 30 days ago and keeps the others', () async {
    await addNote('old', DateTime(2026, 12, 1, 12));
    await addNote('recent', DateTime(2026, 12, 2));
    await addNote('visible', null);
    final store = _CountingStore(database);

    await build(store).run();

    expect(await titles(), unorderedEquals(['recent', 'visible']));
    expect(store.cutoffs.single, DateTime(2026, 12, 1, 12));
  });

  test('purges once per process, however often run is called', () async {
    final store = _CountingStore(database);
    final cleanup = build(store);

    await cleanup.run();
    await cleanup.run();

    expect(store.cutoffs, hasLength(1));
  });

  test('reset arms the purge again', () async {
    final store = _CountingStore(database);
    final cleanup = build(store);
    await cleanup.run();

    cleanup.reset();
    await cleanup.run();

    expect(store.cutoffs, hasLength(2));
  });

  test('a failing purge never stops reading and is tried next start', () async {
    await addNote('old', DateTime(2026, 11, 1));
    final cleanup = build(_CountingStore(database, fails: true));

    await expectLater(cleanup.run(), completes);

    expect(await titles(), ['old']);
  });

  test('without a store nothing is purged', () async {
    await addNote('old', DateTime(2026, 11, 1));

    await StartupCleanup(storage.files, database).run();

    expect(await titles(), ['old']);
  });

  test('files of purged certificates are removed in the same run', () async {
    final db = await database.open();
    storage.write('attachments/z/c.pdf', 'pdf');
    final id = await db.insert('certificates', {
      'title': 'Old',
      'issuer': 'A',
      'issue_date': '2025-01-01',
      'created_at': 1,
      'updated_at': 1,
      'deleted_at': DateTime(2026, 11, 1).millisecondsSinceEpoch,
    });
    await db.insert('certificate_files', {
      'certificate_id': id,
      'relative_path': 'attachments/z/c.pdf',
      'name': 'c.pdf',
      'kind': 'pdf',
      'size_bytes': 3,
    });

    await build(DeletedEntryStore(database)).run();

    expect(storage.hubFile('attachments/z/c.pdf').existsSync(), isFalse);
    expect(await db.query('certificates'), isEmpty);
  });
}
