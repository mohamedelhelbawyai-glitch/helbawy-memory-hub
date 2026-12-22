import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/notes/domain/usecases/discard_note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/get_active_note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/load_notes.dart';
import 'package:my_hub/features/notes/domain/usecases/set_note_favorite.dart';
import 'package:my_hub/features/notes/domain/usecases/watch_note_drafts.dart';
import 'package:my_hub/features/notes/domain/usecases/watch_notes.dart';
import 'package:my_hub/features/notes/presentation/bloc/notes_list_cubit.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';
import 'package:my_hub/shared/list_query/domain/usecases/load_list_sort.dart';
import 'package:my_hub/shared/list_query/domain/usecases/save_list_sort.dart';

import '../../../support/fake_list_sort_repository.dart';
import '../../../support/note_fakes.dart';

void main() {
  late FakeNoteRepository notes;
  late FakeNoteDraftRepository drafts;
  late FakeListSortRepository sorts;
  late NotesListCubit cubit;

  const byTitle = ListSort(SortField.title, SortDirection.ascending);

  NotesListCubit build() {
    final cubit = NotesListCubit(
      loadNotes: LoadNotes(notes),
      watchNotes: WatchNotes(notes),
      setFavorite: SetNoteFavorite(notes),
      getActiveDraft: GetActiveNoteDraft(drafts),
      watchDrafts: WatchNoteDrafts(drafts),
      discardDraft: DiscardNoteDraft(drafts),
      loadSort: LoadListSort(sorts),
      saveSort: SaveListSort(sorts),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  NotesListLoadedState loaded() => cubit.state as NotesListLoadedState;

  setUp(() {
    notes = FakeNoteRepository();
    drafts = FakeNoteDraftRepository(notes: notes);
    notes.drafts = drafts;
    notes.items.addAll([
      aNote(id: 1, title: 'Beta'),
      aNote(id: 2, title: 'Alpha'),
    ]);
    sorts = FakeListSortRepository();
    cubit = build();
  });

  test('applies the sort saved last time and shows the notes in it', () async {
    sorts.saved[ListId.notes] = byTitle;

    await cubit.load();

    expect([for (final note in loaded().shown) note.title], ['Alpha', 'Beta']);
  });

  test('search narrows the shown notes and keeps all of them loaded', () async {
    await cubit.load();

    cubit.search('alp');

    expect(loaded().shown.map((note) => note.title), ['Alpha']);
    expect(loaded().notes, hasLength(2));
  });

  test('filters are kept through a reload', () async {
    await cubit.load();
    cubit.applyFilters(const ListFilters(favoritesOnly: true));
    notes.notifyChanged();
    await pumpEventQueue();

    expect(loaded().query.favoritesOnly, isTrue);
  });

  test('saves a new sort under the notes list', () async {
    await cubit.load();

    cubit.applyFilters(const ListFilters(sort: byTitle));
    await pumpEventQueue();

    expect(sorts.saves, [(ListId.notes, byTitle)]);
  });

  test('clearAll empties search, filters and sort', () async {
    sorts.saved[ListId.notes] = byTitle;
    await cubit.load();
    cubit.search('alp');

    cubit.clearAll();
    await pumpEventQueue();

    expect(loaded().query.search, '');
    expect(loaded().query.sort, isNull);
    expect(sorts.saved, isEmpty);
  });

  test(
    'allTags lists the tags of every note, not only the shown ones',
    () async {
      notes.items
        ..clear()
        ..addAll([
          aNote(id: 1, title: 'A', tags: const ['x']),
          aNote(id: 2, title: 'B', tags: const ['y']),
        ]);
      await cubit.load();
      cubit.search('A');

      expect(loaded().allTags, ['x', 'y']);
    },
  );
}
