import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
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
  late List<NotesListState> states;

  setUp(() {
    notes = FakeNoteRepository();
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
    states = [];
    cubit.stream.listen(states.add);
  });

  tearDown(() => cubit.close());

  NotesListLoadedState loaded() => cubit.state as NotesListLoadedState;

  test('goes from initial through loading to empty', () async {
    expect(cubit.state, isA<NotesListInitialState>());

    await cubit.load();
    await pumpEventQueue();

    expect(states, [isA<NotesListLoadingState>(), isA<NotesListEmptyState>()]);
  });

  test('loads notes and active draft', () async {
    notes.items.add(aNote());
    drafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(title: 'Draft');

    await cubit.load();

    expect(loaded().notes, hasLength(1));
    expect(loaded().activeDraft?.title, 'Draft');
  });

  test('loads active draft on empty state too', () async {
    drafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(title: 'Draft');

    await cubit.load();

    final state = cubit.state as NotesListEmptyState;
    expect(state.activeDraft?.title, 'Draft');
  });

  test('shows a failure, never emptiness, and retries', () async {
    notes.isUnreadable = true;
    await cubit.load();
    expect(cubit.state, isA<NotesListErrorState>());

    notes.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<NotesListEmptyState>());
    expect(notes.listeners, 1);
  });

  test('reloads on note or draft changes while keeping visible rows', () async {
    notes.items.add(aNote(id: 1, title: 'First'));
    await cubit.load();
    await pumpEventQueue();
    states.clear();

    notes.items.add(aNote(id: 2, title: 'Second'));
    notes.notifyChanged();
    await pumpEventQueue();

    expect(states, [isA<NotesListLoadedState>()]);
    expect(loaded().notes, hasLength(2));

    states.clear();
    drafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(title: 'New draft');
    drafts.notifyChanged();
    await pumpEventQueue();

    expect(states, [isA<NotesListLoadedState>()]);
    expect(loaded().activeDraft?.title, 'New draft');
  });

  test(
    'toggleFavorite updates optimistically without changing order',
    () async {
      final older = aNote(
        id: 1,
        title: 'Older',
        updatedAt: DateTime(2026, 12, 1),
      );
      final newer = aNote(
        id: 2,
        title: 'Newer',
        updatedAt: DateTime(2026, 12, 5),
      );
      notes.items.addAll([older, newer]);
      await cubit.load();

      await cubit.toggleFavorite(1);

      expect(loaded().notes.map((n) => n.id), [2, 1]);
      expect(loaded().notes.last.isFavorite, isTrue);
      expect(notes.items.firstWhere((n) => n.id == 1).isFavorite, isTrue);
      expect(loaded().actionFailureCount, 0);
    },
  );

  test(
    'toggleFavorite reverts and increments failure count on error',
    () async {
      notes.items.add(aNote(id: 1, isFavorite: false));
      await cubit.load();
      notes.favoriteFailure = FailureKind.saveFailed;

      await cubit.toggleFavorite(1);

      expect(loaded().notes.single.isFavorite, isFalse);
      expect(loaded().actionFailureCount, 1);
    },
  );

  test('toggleFavorite ignores concurrent taps for the same note', () async {
    notes.items.add(aNote(id: 1, isFavorite: false));
    await cubit.load();
    final hold = notes.holdFavorite = Completer<void>();

    final first = cubit.toggleFavorite(1);
    final second = cubit.toggleFavorite(1);
    await pumpEventQueue();
    expect(loaded().notes.single.isFavorite, isTrue);

    hold.complete();
    await Future.wait([first, second]);

    expect(loaded().notes.single.isFavorite, isTrue);
    expect(notes.items.single.isFavorite, isTrue);
  });

  test('discardDraft removes the draft and reports failure count', () async {
    notes.items.add(aNote(id: 1));
    drafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(title: 'Draft');
    await cubit.load();
    expect(loaded().activeDraft, isNotNull);

    await cubit.discardDraft(NoteDraft.newDraftKey);
    await pumpEventQueue();
    expect(loaded().activeDraft, isNull);
    expect(drafts.drafts, isEmpty);

    drafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(title: 'Again');
    drafts.notifyChanged();
    await pumpEventQueue();
    drafts.deleteFailure = FailureKind.saveFailed;

    await cubit.discardDraft(NoteDraft.newDraftKey);
    expect(loaded().actionFailureCount, 1);
  });

  test('stops listening to notes and drafts when closed', () async {
    await cubit.load();

    await cubit.close();

    expect(notes.listeners, 0);
  });
}
