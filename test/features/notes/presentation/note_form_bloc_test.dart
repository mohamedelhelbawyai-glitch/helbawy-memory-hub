import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/entities/note_markdown.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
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

  NoteFormBloc buildBloc() => NoteFormBloc(
    getNote: GetNote(notes),
    saveNewNote: SaveNewNote(notes),
    updateNote: UpdateNote(notes),
    validateNote: const ValidateNote(),
    getDraft: GetNoteDraft(drafts),
    saveDraft: SaveNoteDraft(drafts),
    discardDraft: DiscardNoteDraft(drafts),
  );

  setUp(() {
    notes = FakeNoteRepository();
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

  test(
    'starts in Loading and opens blank New note with NoteType.idea',
    () async {
      expect(bloc.state, isA<NoteFormLoadingState>());

      await send(const NoteFormStartedEvent());

      expect(editing().isNew, isTrue);
      expect(editing().draft.type, NoteType.idea);
      expect(editing().hasContent, isFalse);
      expect(editing().mode, NoteEditorMode.write);
    },
  );

  test('resumes an existing new draft on Started', () async {
    drafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(
      title: 'Saved draft',
      body: 'Body text',
      type: NoteType.work,
      tags: ['alpha'],
    );

    await send(const NoteFormStartedEvent());

    expect(editing().draft.title, 'Saved draft');
    expect(editing().draft.body, 'Body text');
    expect(editing().draft.type, NoteType.work);
    expect(editing().draft.tags, ['alpha']);
    expect(editing().hasContent, isTrue);
  });

  test(
    'updates title (80 rune cap), body, type, tags, and Write/Preview mode',
    () async {
      await send(const NoteFormStartedEvent());

      await send(NoteFormTitleChangedEvent('x' * 95));
      await send(const NoteFormBodyChangedEvent('Hello world'));
      await send(const NoteFormTypeChangedEvent(NoteType.personal));
      await send(const NoteFormTagAddedEvent('#tag1'));
      await send(const NoteFormTagAddedEvent('tag2'));
      await send(const NoteFormTagRemovedEvent('tag2'));
      await send(const NoteFormModeChangedEvent(NoteEditorMode.preview));

      expect(editing().draft.title, hasLength(80));
      expect(editing().draft.body, 'Hello world');
      expect(editing().draft.type, NoteType.personal);
      expect(editing().draft.tags, ['tag1']);
      expect(editing().mode, NoteEditorMode.preview);
    },
  );

  test(
    'FormatApplied updates body and propagates cursor/selection offsets',
    () async {
      await send(const NoteFormStartedEvent());
      await send(const NoteFormBodyChangedEvent('Hello world'));

      await send(
        const NoteFormFormatAppliedEvent(
          action: NoteFormatAction.bold,
          selectionStart: 6,
          selectionEnd: 11,
        ),
      );

      expect(editing().draft.body, 'Hello **world**');
      expect(editing().selectionStart, 8);
      expect(editing().selectionEnd, 13);
      expect(editing().formatRevision, 1);

      await send(
        const NoteFormFormatAppliedEvent(
          action: NoteFormatAction.link,
          selectionStart: 0,
          selectionEnd: 5,
          linkUrl: 'https://example.com',
          linkLabel: 'Greeting',
        ),
      );

      expect(editing().draft.body, '[Greeting](https://example.com) **world**');
      expect(editing().selectionStart, 31);
      expect(editing().selectionEnd, 31);
      expect(editing().formatRevision, 2);
    },
  );

  test(
    'coalesces single-flight draft persists and deletes when cleared',
    () async {
      await send(const NoteFormStartedEvent());
      final hold = drafts.holdSave = Completer<void>();

      bloc
        ..add(const NoteFormTitleChangedEvent('A'))
        ..add(const NoteFormTitleChangedEvent('AB'))
        ..add(const NoteFormTitleChangedEvent('ABC'));
      await pumpEventQueue();
      expect(drafts.saveCalls, 1);

      hold.complete();
      await pumpEventQueue();

      expect(drafts.saveCalls, 2);
      expect(drafts.drafts[NoteDraft.newDraftKey]?.title, 'ABC');

      await send(const NoteFormTitleChangedEvent('   '));
      expect(editing().hasContent, isFalse);
      expect(drafts.drafts[NoteDraft.newDraftKey], isNull);
    },
  );

  test(
    'FlushDraftRequested persists pending draft changes immediately',
    () async {
      await send(const NoteFormStartedEvent());
      final hold = drafts.holdSave = Completer<void>();
      bloc.add(const NoteFormBodyChangedEvent('Line 1'));
      await pumpEventQueue();
      bloc.add(const NoteFormBodyChangedEvent('Line 1\nLine 2'));
      bloc.add(const NoteFormFlushDraftRequestedEvent());
      hold.complete();
      await pumpEventQueue();

      expect(drafts.drafts[NoteDraft.newDraftKey]?.body, 'Line 1\nLine 2');
    },
  );

  test('close() never starts new DB writes', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormTitleChangedEvent('Draft'));
    final savesBefore = drafts.saveCalls;
    final deletesBefore = drafts.deleteCalls;

    await bloc.close();
    await pumpEventQueue();

    expect(drafts.saveCalls, savesBefore);
    expect(drafts.deleteCalls, deletesBefore);
  });

  test('SaveRequested rejects when both Title and Body are empty', () async {
    await send(const NoteFormStartedEvent());

    await send(const NoteFormSaveRequestedEvent());

    expect(editing().showEmptyError, isTrue);
    expect(editing().rejectedSaveCount, 1);
    expect(notes.created, isEmpty);

    await send(const NoteFormTitleChangedEvent('Now filled'));
    expect(editing().showEmptyError, isFalse);
  });

  test(
    'SaveRequested saves Title-only note and Body-only note with auto-title',
    () async {
      await send(const NoteFormStartedEvent());
      await send(const NoteFormTitleChangedEvent('Title only'));
      await send(const NoteFormSaveRequestedEvent());

      expect(bloc.state, isA<NoteFormSavedState>());
      expect(notes.items.single.title, 'Title only');
      expect(notes.items.single.body, '');

      final second = buildBloc();
      addTearDown(second.close);
      second.add(const NoteFormStartedEvent());
      await pumpEventQueue();
      second.add(const NoteFormBodyChangedEvent('# First heading\nDetails'));
      second.add(const NoteFormSaveRequestedEvent());
      await pumpEventQueue();

      expect(second.state, isA<NoteFormSavedState>());
      expect(notes.items.last.title, 'First heading');
      expect(drafts.drafts, isEmpty);
    },
  );

  test('storageFull and saveFailed keep draft and editor intact', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormTitleChangedEvent('Important'));
    notes.createFailure = FailureKind.storageFull;

    await send(const NoteFormSaveRequestedEvent());

    expect(editing().isSaving, isFalse);
    expect(editing().saveFailure, FailureKind.storageFull);
    expect(editing().saveFailureCount, 1);
    expect(editing().draft.title, 'Important');
    expect(drafts.drafts[NoteDraft.newDraftKey]?.title, 'Important');

    notes.createFailure = FailureKind.saveFailed;
    await send(const NoteFormSaveRequestedEvent());
    expect(editing().saveFailure, FailureKind.saveFailed);
    expect(editing().saveFailureCount, 2);
  });

  test(
    'ignores concurrent SaveRequested while saving is in progress',
    () async {
      await send(const NoteFormStartedEvent());
      await send(const NoteFormTitleChangedEvent('Once'));
      final hold = notes.holdSave = Completer<void>();

      bloc
        ..add(const NoteFormSaveRequestedEvent())
        ..add(const NoteFormSaveRequestedEvent());
      await pumpEventQueue();
      expect(editing().isSaving, isTrue);

      hold.complete();
      await pumpEventQueue();

      expect(bloc.state, isA<NoteFormSavedState>());
      expect(notes.created, hasLength(1));
    },
  );

  test('DiscardRequested deletes new draft and emits Discarded', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormTitleChangedEvent('Throwaway'));
    expect(drafts.drafts[NoteDraft.newDraftKey], isNotNull);

    await send(const NoteFormDiscardRequestedEvent());

    expect(bloc.state, const NoteFormDiscardedState());
    expect(drafts.drafts[NoteDraft.newDraftKey], isNull);
  });

  test('an edit made while saving cannot bring the draft back', () async {
    await send(const NoteFormStartedEvent());
    await send(const NoteFormTitleChangedEvent('Once'));
    final hold = notes.holdSave = Completer<void>();

    bloc.add(const NoteFormSaveRequestedEvent());
    await pumpEventQueue();
    bloc.add(const NoteFormTitleChangedEvent('Once more'));
    await pumpEventQueue();
    hold.complete();
    await pumpEventQueue();

    expect(bloc.state, isA<NoteFormSavedState>());
    expect(notes.items.single.title, 'Once');
    expect(drafts.drafts, isEmpty);
  });
}
