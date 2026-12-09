import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/notes/domain/usecases/discard_note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/get_active_note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/load_notes.dart';
import 'package:my_hub/features/notes/domain/usecases/set_note_favorite.dart';
import 'package:my_hub/features/notes/domain/usecases/watch_note_drafts.dart';
import 'package:my_hub/features/notes/domain/usecases/watch_notes.dart';
import 'package:my_hub/features/notes/presentation/bloc/notes_list_cubit.dart';

import '../../../support/note_fakes.dart';

void main() {
  late FakeNoteRepository notes;
  late FakeNoteDraftRepository drafts;
  late NotesListCubit cubit;

  setUp(() async {
    notes = FakeNoteRepository()
      ..items.addAll([aNote(id: 1), aNote(id: 2), aNote(id: 3)]);
    drafts = FakeNoteDraftRepository(notes: notes);
    notes.drafts = drafts;
    cubit = NotesListCubit(
      loadNotes: LoadNotes(notes),
      watchNotes: WatchNotes(notes),
      setFavorite: SetNoteFavorite(notes),
      getActiveDraft: GetActiveNoteDraft(drafts),
      watchDrafts: WatchNoteDrafts(drafts),
      discardDraft: DiscardNoteDraft(drafts),
    );
    await cubit.load();
  });

  tearDown(() => cubit.close());

  NotesListLoadedState loaded() => cubit.state as NotesListLoadedState;

  test('a long press starts a selection of that note', () {
    cubit.enterSelection(2);

    expect(loaded().selectedIds, {2});
    expect(loaded().isSelecting, isTrue);
  });

  test('tapping notes adds and removes them from the selection', () {
    cubit
      ..enterSelection(1)
      ..toggleSelection(3);
    expect(loaded().selectedIds, {1, 3});

    cubit.toggleSelection(1);
    expect(loaded().selectedIds, {3});
  });

  test('deselecting the last note ends the selection', () {
    cubit
      ..enterSelection(1)
      ..toggleSelection(1);

    expect(loaded().isSelecting, isFalse);
  });

  test('exitSelection clears it', () {
    cubit
      ..enterSelection(1)
      ..toggleSelection(2)
      ..exitSelection();

    expect(loaded().selectedIds, isEmpty);
  });

  test('the star is ignored while selecting', () async {
    cubit.enterSelection(1);

    await cubit.toggleFavorite(2);

    expect(notes.items.firstWhere((n) => n.id == 2).isFavorite, isFalse);
  });

  test('a reload drops selected notes that are gone', () async {
    cubit
      ..enterSelection(1)
      ..toggleSelection(2);

    notes.items.removeWhere((n) => n.id == 2);
    notes.notifyChanged();
    await pumpEventQueue();

    expect(loaded().selectedIds, {1});
  });

  test(
    'a reload that removes every selected note ends the selection',
    () async {
      cubit.enterSelection(1);

      notes.items.removeWhere((n) => n.id == 1);
      notes.notifyChanged();
      await pumpEventQueue();

      expect(loaded().isSelecting, isFalse);
    },
  );
}
