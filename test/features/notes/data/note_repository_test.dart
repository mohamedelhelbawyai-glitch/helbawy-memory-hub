import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/data/datasources/note_local_datasource.dart';
import 'package:my_hub/features/notes/data/repositories/note_count_impl.dart';
import 'package:my_hub/features/notes/data/repositories/note_draft_repository_impl.dart';
import 'package:my_hub/features/notes/data/repositories/note_repository_impl.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/preferences_handler.dart';
import 'package:my_hub/handlers/secure_storage_handler.dart';
import 'package:my_hub/shared/local_data/data/repositories/local_data_repository_impl.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/preferences/data/repositories/preferences_repository_impl.dart';
import 'package:my_hub/shared/security/data/repositories/lock_repository_impl.dart';
import 'package:my_hub/shared/security/domain/usecases/erase_app_data.dart';

import '../../../support/fakes.dart';
import '../../../support/temp_storage.dart';

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late TestClock clock;
  late NoteDraftRepositoryImpl draftRepository;
  late NoteRepositoryImpl repository;

  (NoteRepositoryImpl, NoteDraftRepositoryImpl) build(AppDatabase db) {
    final datasource = NoteLocalDatasource(db);
    final cleanup = StartupCleanup(storage.files, db);
    final drafts = NoteDraftRepositoryImpl(datasource, cleanup, clock.call);
    final notes = NoteRepositoryImpl(
      datasource,
      cleanup,
      clock.call,
      onDraftsChanged: drafts.notifyChanged,
    );
    return (notes, drafts);
  }

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    clock = TestClock();
    (repository, draftRepository) = build(database);
  });

  T value<T>(Result<T> result) => switch (result) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.kind}: ${failure.exception}'),
  };

  Matcher failsWith(FailureKind kind) => isA<Failed<Object?>>().having(
    (failed) => failed.failure.kind,
    'kind',
    kind,
  );

  test('create persists tags across reopen, clears new draft atomically, and emits changes', () async {
    var noteEvents = 0;
    var draftEvents = 0;
    final noteSub = repository.changes.listen((_) => noteEvents++);
    final draftSub = draftRepository.changes.listen((_) => draftEvents++);
    addTearDown(noteSub.cancel);
    addTearDown(draftSub.cancel);

    value(
      await draftRepository.saveDraft(
        const NoteDraft(title: 'Draft', body: 'Body', tags: ['draft-tag']),
      ),
    );
    expect(value(await draftRepository.findDraft('new')), isNotNull);

    clock.advance(const Duration(seconds: 5));
    final id = value(
      await repository.create(
        const NoteDraft(
          title: 'Sprint Notes',
          body: '# Goals\nShip v1',
          type: NoteType.work,
          tags: ['mobile', 'q4'],
        ),
      ),
    );

    await Future<void>.delayed(Duration.zero);
    expect(noteEvents, 1);
    expect(draftEvents, 2); // saveDraft + create clearing 'new'

    await database.close();
    (repository, draftRepository) = build(storage.database());

    final stored = value(await repository.find(id));
    expect(stored.title, 'Sprint Notes');
    expect(stored.body, '# Goals\nShip v1');
    expect(stored.type, NoteType.work);
    expect(stored.tags, ['mobile', 'q4']);
    expect(stored.isFavorite, isFalse);
    expect(stored.createdAt, clock.now);
    expect(stored.updatedAt, clock.now);
    expect(value(await draftRepository.findDraft('new')), isNull);
  });

  test('list orders by updatedAt DESC, createdAt DESC, id DESC', () async {
    final id1 = value(await repository.create(const NoteDraft(title: 'first')));
    final id2 = value(
      await repository.create(const NoteDraft(title: 'second')),
    );
    clock.advance(const Duration(seconds: 1));
    final id3 = value(await repository.create(const NoteDraft(title: 'third')));
    clock.advance(const Duration(seconds: 1));
    await repository.update(id1, const NoteDraft(title: 'first-updated'));

    final titles = [for (final n in value(await repository.list())) n.title];
    expect(titles, ['first-updated', 'third', 'second']);
    expect(id2, greaterThan(id1));
    expect(id3, greaterThan(id2));
    expect(value(await repository.count()), 3);
  });

  test('setFavorite persists isFavorite without changing updatedAt', () async {
    final id = value(
      await repository.create(const NoteDraft(title: 'Star me')),
    );
    final initialUpdated = value(await repository.find(id)).updatedAt;
    clock.advance(const Duration(hours: 2));

    value(await repository.setFavorite(id, isFavorite: true));

    final favorited = value(await repository.find(id));
    expect(favorited.isFavorite, isTrue);
    expect(favorited.updatedAt, initialUpdated);

    value(await repository.setFavorite(id, isFavorite: false));
    expect(value(await repository.find(id)).isFavorite, isFalse);
    expect(
      await repository.setFavorite(999, isFavorite: true),
      failsWith(FailureKind.notFound),
    );
  });

  test('update refreshes updatedAt, keeps createdAt and isFavorite, replaces tags, and clears edit draft', () async {
    final id = value(
      await repository.create(
        const NoteDraft(title: 'Initial', body: 'One', tags: ['old']),
      ),
    );
    final created = value(await repository.find(id)).createdAt;
    value(await repository.setFavorite(id, isFavorite: true));
    value(
      await draftRepository.saveDraft(
        NoteDraft(noteId: id, title: 'Unsaved', body: 'Two'),
      ),
    );
    expect(value(await draftRepository.findDraft('edit:$id')), isNotNull);

    clock.advance(const Duration(days: 1));
    value(
      await repository.update(
        id,
        const NoteDraft(
          title: 'Updated',
          body: 'Final',
          type: NoteType.personal,
          tags: ['new1', 'new2'],
        ),
      ),
    );

    final updated = value(await repository.find(id));
    expect(updated.title, 'Updated');
    expect(updated.body, 'Final');
    expect(updated.type, NoteType.personal);
    expect(updated.tags, ['new1', 'new2']);
    expect(updated.isFavorite, isTrue);
    expect(updated.createdAt, created);
    expect(updated.updatedAt, clock.now);
    expect(value(await draftRepository.findDraft('edit:$id')), isNull);

    expect(
      await repository.update(999, const NoteDraft(title: 'Missing')),
      failsWith(FailureKind.notFound),
    );
  });

  test('deleteMany soft-deletes in one transaction without changing updatedAt and clears edit drafts', () async {
    final id1 = value(await repository.create(const NoteDraft(title: 'One')));
    final id2 = value(await repository.create(const NoteDraft(title: 'Two')));
    final updated1 = value(await repository.find(id1)).updatedAt;
    value(await draftRepository.saveDraft(NoteDraft(noteId: id1, title: 'D1')));
    value(await draftRepository.saveDraft(const NoteDraft(title: 'New stays')));

    clock.advance(const Duration(minutes: 10));
    value(await repository.deleteMany([id1, id2]));

    expect(value(await repository.list()), isEmpty);
    expect(value(await repository.count()), 0);
    expect(await repository.find(id1), failsWith(FailureKind.notFound));
    expect(value(await draftRepository.findDraft('edit:$id1')), isNull);
    expect(value(await draftRepository.findDraft('new'))?.title, 'New stays');

    final rawRows = await (await database.open()).query('notes');
    expect(rawRows.every((r) => r['deleted_at'] != null), isTrue);
    expect(rawRows.first['updated_at'], updated1.millisecondsSinceEpoch);
  });

  test(
    'deleteMany rolls back atomically if any id is missing or already deleted',
    () async {
      final id = value(await repository.create(const NoteDraft(title: 'Safe')));
      value(
        await draftRepository.saveDraft(NoteDraft(noteId: id, title: 'Keep')),
      );

      final result = await repository.deleteMany([id, 999]);

      expect(result, failsWith(FailureKind.notFound));
      expect(value(await repository.count()), 1);
      expect(value(await draftRepository.findDraft('edit:$id'))?.title, 'Keep');
    },
  );

  test(
    'restoreMany restores all fields, tags, favorite, and timestamps unchanged',
    () async {
      final id = value(
        await repository.create(
          const NoteDraft(
            title: 'Restorable',
            body: 'Content',
            type: NoteType.work,
            tags: ['t1', 't2'],
          ),
        ),
      );
      value(await repository.setFavorite(id, isFavorite: true));
      final before = value(await repository.find(id));

      value(await repository.deleteMany([id]));
      clock.advance(const Duration(minutes: 5));
      value(await repository.restoreMany([id]));

      final after = value(await repository.find(id));
      expect(after, before);
    },
  );

  test(
    'SQLITE_FULL maps to storageFull and trigger errors map to saveFailed',
    () async {
      final db = await database.open();
      final pages = (await db.rawQuery('PRAGMA page_count'))
          .single
          .values
          .single;
      await db.rawQuery('PRAGMA max_page_count = $pages');

      expect(
        await repository.create(NoteDraft(title: 'Huge', body: 'x' * 200000)),
        failsWith(FailureKind.storageFull),
      );

      await db.rawQuery('PRAGMA max_page_count = 1073741823');
      await db.execute(
        'CREATE TRIGGER abort_notes BEFORE INSERT ON notes '
        "BEGIN SELECT RAISE(ABORT, 'broken'); END",
      );

      expect(
        await repository.create(const NoteDraft(title: 'Fail')),
        failsWith(FailureKind.saveFailed),
      );
    },
  );

  for (final damage in ['damaged', 'lost']) {
    test(
      'a $damage database maps reads to storageUnreadable and keeps damaged bytes',
      () async {
        await repository.create(const NoteDraft(title: 'Kept'));
        await database.close();
        List<int>? damagedBytes;
        if (damage == 'damaged') {
          storage.databaseFile.writeAsStringSync('garbage ' * 200);
          damagedBytes = storage.databaseFile.readAsBytesSync();
        } else {
          storage.databaseFile.deleteSync();
        }
        (repository, draftRepository) = build(storage.database());

        expect(
          await repository.list(),
          failsWith(FailureKind.storageUnreadable),
        );
        expect(
          await repository.count(),
          failsWith(FailureKind.storageUnreadable),
        );
        expect(
          await repository.find(1),
          failsWith(FailureKind.storageUnreadable),
        );
        if (damagedBytes != null) {
          expect(storage.databaseFile.readAsBytesSync(), damagedBytes);
        }
      },
    );
  }

  test(
    'EraseAppData removes all visible notes, soft-deleted notes, and drafts',
    () async {
      emptyStorage();
      final id1 = value(
        await repository.create(const NoteDraft(title: 'Visible')),
      );
      final id2 = value(
        await repository.create(const NoteDraft(title: 'Deleted')),
      );
      value(await repository.deleteMany([id2]));
      value(
        await draftRepository.saveDraft(NoteDraft(noteId: id1, title: 'Edit')),
      );
      value(await draftRepository.saveDraft(const NoteDraft(title: 'New')));

      final preferencesHandler = PreferencesHandler();
      final erase = EraseAppData(
        LocalDataRepositoryImpl(
          storage.files,
          database,
          StartupCleanup(storage.files, database),
        ),
        LockRepositoryImpl(
          preferencesHandler,
          SecureStorageHandler(),
          FakeInstallMarker(),
        ),
        PreferencesRepositoryImpl(preferencesHandler),
      );

      expect(await erase(), isA<Success<void>>());
      expect(storage.databaseFile.existsSync(), isFalse);
      expect(storage.sidecar.existsSync(), isFalse);

      (repository, draftRepository) = build(storage.database());
      expect(value(await repository.list()), isEmpty);
      expect(value(await draftRepository.mostRecentDraft()), isNull);
    },
  );

  test(
    'NoteCountImpl.watch emits current count and updates on changes',
    () async {
      final counts = <int>[];
      final sub = NoteCountImpl(repository)
          .watch()
          .listen((result) => counts.add(value(result)));
      addTearDown(sub.cancel);

      Future<void> reaches(int length) async {
        while (counts.length < length) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      }

      await reaches(1);
      final id = value(await repository.create(const NoteDraft(title: 'One')));
      await reaches(2);
      await repository.deleteMany([id]);
      await reaches(3);
      await repository.restoreMany([id]);
      await reaches(4);

      expect(counts, [0, 1, 0, 1]);
    },
  );
}
