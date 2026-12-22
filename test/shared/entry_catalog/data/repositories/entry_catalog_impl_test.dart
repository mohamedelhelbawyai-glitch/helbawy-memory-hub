import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/entry_catalog/data/repositories/entry_catalog_impl.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/local_data/domain/data_changes.dart';

import '../../../../support/temp_storage.dart';

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late DataChanges bus;
  late EntryCatalogImpl catalog;

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    bus = DataChanges();
    catalog = EntryCatalogImpl(
      database,
      StartupCleanup(storage.files, database),
      bus,
    );
  });

  Future<List<IndexedEntry>> index() async => switch (await catalog.index()) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.kind}'),
  };

  Future<int> addCertificate({
    String title = 'Cloud',
    String issuer = 'Academy',
    int updated = 1000,
    int? deleted,
    int favorite = 0,
  }) async => (await database.open()).insert('certificates', {
    'title': title,
    'issuer': issuer,
    'issue_date': '2025-03-14',
    'created_at': 1000,
    'updated_at': updated,
    'deleted_at': deleted,
    'is_favorite': favorite,
  });

  Future<int> addNote({
    String title = 'Idea',
    String body = 'Body text',
    int updated = 2000,
    int? deleted,
  }) async => (await database.open()).insert('notes', {
    'title': title,
    'body': body,
    'note_type': 'idea',
    'is_favorite': 1,
    'created_at': 1000,
    'updated_at': updated,
    'deleted_at': deleted,
  });

  Future<int> addGoal({
    String title = 'Read',
    String? area,
    String? why,
    int updated = 3000,
    int? deleted,
  }) async => (await database.open()).insert('goals', {
    'title': title,
    'area': area,
    'why_it_matters': why,
    'status': 'planned',
    'progress': 0,
    'created_at': 1000,
    'updated_at': updated,
    'deleted_at': deleted,
  });

  test('indexes entries of the three types, newest updated first', () async {
    final certificate = await addCertificate();
    final note = await addNote();
    final goal = await addGoal();

    final entries = await index();

    expect(entries.map((entry) => entry.ref), [
      EntryRef(EntryType.goal, goal),
      EntryRef(EntryType.note, note),
      EntryRef(EntryType.certificate, certificate),
    ]);
  });

  test('leaves out entries that are in Recently Deleted', () async {
    await addCertificate(deleted: 5000);
    await addNote(deleted: 5000);
    await addGoal(deleted: 5000);
    final kept = await addNote(title: 'Kept');

    expect((await index()).map((entry) => entry.ref.id), [kept]);
  });

  test(
    'uses the issuer, the note body and the goal area and reason as preview',
    () async {
      await addCertificate(issuer: 'Example Academy');
      await addNote(body: 'x' * 3000);
      await addGoal(area: 'Personal', why: 'Focus');

      final previews = {
        for (final entry in await index()) entry.ref.type: entry.preview,
      };

      expect(previews[EntryType.certificate], 'Example Academy');
      expect(previews[EntryType.note], hasLength(2000));
      expect(previews[EntryType.goal], 'Personal Focus');
    },
  );

  test('a goal without area or reason has an empty preview', () async {
    await addGoal();

    expect((await index()).single.preview, '');
  });

  test('attaches tags in their order and the favorite flag', () async {
    final db = await database.open();
    final certificate = await addCertificate(favorite: 1);
    final note = await addNote();
    final goal = await addGoal();
    await db.insert('certificate_tags', {
      'certificate_id': certificate,
      'position': 1,
      'label': 'second',
    });
    await db.insert('certificate_tags', {
      'certificate_id': certificate,
      'position': 0,
      'label': 'first',
    });
    await db.insert('note_tags', {
      'note_id': note,
      'position': 0,
      'label': 'work',
    });
    await db.insert('goal_tags', {
      'goal_id': goal,
      'position': 0,
      'label': 'books',
    });

    final byType = {for (final entry in await index()) entry.ref.type: entry};

    expect(byType[EntryType.certificate]!.tags, ['first', 'second']);
    expect(byType[EntryType.certificate]!.isFavorite, isTrue);
    expect(byType[EntryType.note]!.tags, ['work']);
    expect(byType[EntryType.note]!.isFavorite, isTrue);
    expect(byType[EntryType.goal]!.tags, ['books']);
    expect(byType[EntryType.goal]!.isFavorite, isFalse);
  });

  test('keeps dates as local times from stored milliseconds', () async {
    await addNote(updated: 1735689600000);

    final entry = (await index()).single;

    expect(entry.updatedAt, DateTime.fromMillisecondsSinceEpoch(1735689600000));
  });

  test('changes follows the shared bus', () async {
    final seen = <void>[];
    final subscription = catalog.changes.listen(seen.add);

    bus.notify();
    await Future<void>.delayed(Duration.zero);

    expect(seen, hasLength(1));
    await subscription.cancel();
  });
}
