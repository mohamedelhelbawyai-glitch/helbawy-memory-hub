import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/discard_note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/get_note.dart';
import 'package:my_hub/features/notes/domain/usecases/get_note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/save_new_note.dart';
import 'package:my_hub/features/notes/domain/usecases/save_note_draft.dart';
import 'package:my_hub/features/notes/domain/usecases/update_note.dart';
import 'package:my_hub/features/notes/domain/usecases/validate_note.dart';
import 'package:my_hub/features/notes/presentation/bloc/note_form_bloc.dart';

import '../../../support/note_fakes.dart';

void main() {
  late FakeNoteRepository notes;
  late FakeNoteDraftRepository drafts;
  late NoteFormBloc bloc;
  final editKey = NoteDraft.editDraftKey(1);

  NoteFormBloc buildBloc([int id = 1]) => NoteFormBloc(
    noteId: id,
    getNote: GetNote(notes),
    saveNewNote: SaveNewNote(notes),
    updateNote: UpdateNote(notes),
    validateNote: const ValidateNote(),
    getDraft: GetNoteDraft(drafts),
    saveDraft: SaveNoteDraft(drafts),
    discardDraft: DiscardNoteDraft(drafts),
  );

  setUp(() {
    notes = FakeNoteRepository()
      ..items.add(
        aNote(
          id: 1,
          title: 'Saved title',
          body: 'Saved body',
          updatedAt: DateTime(2026, 12, 1),
        ),
      );
    drafts = FakeNoteDraftRepository(notes: notes);
    notes.drafts = drafts;
    bloc = buildBloc();
  });

  tearDown(() => bloc.close());

  NoteFormEditingState editing() => bloc.state as NoteFormEditingState;

  Future<void> send(NoteFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  test('opens the saved note, clean', () async {
    await send(const NoteFormStartedEvent());

    expect(editing().isNew, isFalse);
    expect(editing().draft.title, 'Saved title');
    expect(editing().hasChanges, isFalse);
  });

  test('resumes the edit draft of that note', () async {
    drafts.drafts[editKey] = const NoteDraft(
      noteId: 1,
      title: 'Half edited',
      body: 'Saved body',
    );

    await send(const NoteFormStartedEvent());

    expect(editing().draft.title, 'Half edited');
    expect(editing().hasChanges, isTrue);
  });

  test('a missing note is gone and its orphan draft is cleaned', () async {
    drafts.drafts[NoteDraft.editDraftKey(9)] = const NoteDraft(noteId: 9);
    final other = buildBloc(9);
    addTearDown(other.close);

    other.add(const NoteFormStartedEvent());
    await pumpEventQueue();

    expect(other.state, isA<NoteFormNotFoundState>());
    expect(drafts.drafts, isEmpty);
  });

  test('a read failure can be retried', () async {
    notes.isUnreadable = true;
    await send(const NoteFormStartedEvent());
    expect(bloc.state, isA<NoteFormLoadErrorState>());

    notes.isUnreadable = false;
    await send(const NoteFormStartedEvent());

    expect(bloc.state, isA<NoteFormEditingState>());
  });

  test('keeps an edit draft only while the note differs', () async {
    await send(const NoteFormStartedEvent());

    await send(const NoteFormBodyChangedEvent('Changed'));
    expect(drafts.drafts[editKey]?.body, 'Changed');

    await send(const NoteFormBodyChangedEvent('Saved body'));
    expect(editing().hasChanges, isFalse);
    expect(drafts.drafts[editKey], isNull);
  });

  test('saving without changes leaves the note and its date alone', () async {
    await send(const NoteFormStartedEvent());

    await send(const NoteFormSaveRequestedEvent());

    expect(bloc.state, isA<NoteFormDiscardedState>());
    expect(notes.items.single.updatedAt, DateTime(2026, 12, 1));
  });

  test('saving changes updates the note and clears the draft', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormBodyChangedEvent('Changed'));

    await send(const NoteFormSaveRequestedEvent());

    expect(bloc.state, isA<NoteFormSavedState>());
    expect(notes.items.single.body, 'Changed');
    expect(notes.items.single.updatedAt, isNot(DateTime(2026, 12, 1)));
    expect(drafts.drafts, isEmpty);
  });

  test('clearing only the title takes it from the body', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormTitleChangedEvent(''));

    await send(const NoteFormSaveRequestedEvent());

    expect(bloc.state, isA<NoteFormSavedState>());
    expect(notes.items.single.title, 'Saved body');
  });

  test('clearing title and body is refused and the note stays', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormTitleChangedEvent(''));
    await send(const NoteFormBodyChangedEvent(''));

    await send(const NoteFormSaveRequestedEvent());

    expect(editing().showEmptyError, isTrue);
    expect(notes.items.single.title, 'Saved title');
  });

  test('a failed save keeps the edit draft and the note', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormBodyChangedEvent('Changed'));
    notes.updateFailure = FailureKind.storageFull;

    await send(const NoteFormSaveRequestedEvent());

    expect(editing().saveFailure, FailureKind.storageFull);
    expect(editing().isSaving, isFalse);
    expect(drafts.drafts[editKey]?.body, 'Changed');
    expect(notes.items.single.body, 'Saved body');
  });

  test('a note deleted meanwhile is gone on save', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormBodyChangedEvent('Changed'));
    notes.items.clear();

    await send(const NoteFormSaveRequestedEvent());

    expect(bloc.state, isA<NoteFormNotFoundState>());
  });

  test('Discard clears the edit draft and returns to the note', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormBodyChangedEvent('Changed'));

    await send(const NoteFormDiscardRequestedEvent());

    expect(bloc.state, const NoteFormDiscardedState(returnNoteId: 1));
    expect(drafts.drafts[editKey], isNull);
  });
}
