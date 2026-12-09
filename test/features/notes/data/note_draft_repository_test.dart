import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/data/datasources/note_local_datasource.dart';
import 'package:my_hub/features/notes/data/repositories/note_draft_repository_impl.dart';
import 'package:my_hub/features/notes/data/repositories/note_repository_impl.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';

import '../../../support/fakes.dart';
import '../../../support/temp_storage.dart';

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late TestClock clock;
  late NoteDraftRepositoryImpl draftRepository;
  late NoteRepositoryImpl noteRepository;

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    clock = TestClock();
    final datasource = NoteLocalDatasource(database);
    final cleanup = StartupCleanup(storage.files, database);
    draftRepository = NoteDraftRepositoryImpl(datasource, cleanup, clock.call);
    noteRepository = NoteRepositoryImpl(
      datasource,
      cleanup,
      clock.call,
      onDraftsChanged: draftRepository.notifyChanged,
    );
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

  test(
    'saveDraft, findDraft, and deleteDraft round-trip across reopen',
    () async {
      value(
        await draftRepository.saveDraft(
          const NoteDraft(
            title: 'Idea title',
            body: '# Heading\nBody',
            type: NoteType.personal,
            tags: ['alpha', 'beta'],
          ),
        ),
      );

      await database.close();
      final reopened = storage.database();
      final reopenedDrafts = NoteDraftRepositoryImpl(
        NoteLocalDatasource(reopened),
        StartupCleanup(storage.files, reopened),
        clock.call,
      );

      final found = value(await reopenedDrafts.findDraft('new'));
      expect(found, isNotNull);
      expect(found!.title, 'Idea title');
      expect(found.body, '# Heading\nBody');
      expect(found.type, NoteType.personal);
      expect(found.tags, ['alpha', 'beta']);
      expect(found.updatedAt, clock.now);

      value(await reopenedDrafts.deleteDraft('new'));
      expect(value(await reopenedDrafts.findDraft('new')), isNull);
    },
  );

  test(
    'mostRecentDraft uses updated_at DESC and deterministic new tie-break',
    () async {
      final noteId = value(
        await noteRepository.create(const NoteDraft(title: 'Saved')),
      );

      value(
        await draftRepository.saveDraft(
          NoteDraft(noteId: noteId, title: 'Edit'),
        ),
      );
      value(await draftRepository.saveDraft(const NoteDraft(title: 'New')));

      final mostRecent = value(await draftRepository.mostRecentDraft());
      expect(mostRecent?.draftKey, 'new');

      clock.advance(const Duration(seconds: 1));
      value(
        await draftRepository.saveDraft(
          NoteDraft(noteId: noteId, title: 'Newer Edit'),
        ),
      );
      expect(
        value(await draftRepository.mostRecentDraft())?.draftKey,
        'edit:$noteId',
      );
    },
  );

  test('mostRecentDraft and findDraft skip soft-deleted notes', () async {
    final noteId = value(
      await noteRepository.create(const NoteDraft(title: 'Saved')),
    );
    value(
      await draftRepository.saveDraft(NoteDraft(noteId: noteId, title: 'Edit')),
    );

    final db = await database.open();
    await db.update(
      'notes',
      {'deleted_at': clock.now.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [noteId],
    );

    expect(value(await draftRepository.mostRecentDraft()), isNull);
    expect(value(await draftRepository.findDraft('edit:$noteId')), isNull);
  });

  test(
    'saveDraft for missing or deleted note maps FK failure to notFound',
    () async {
      expect(
        await draftRepository.saveDraft(
          const NoteDraft(noteId: 999, title: 'Ghost'),
        ),
        failsWith(FailureKind.notFound),
      );
    },
  );
}
