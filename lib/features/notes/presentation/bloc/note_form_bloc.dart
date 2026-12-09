import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/entities/note_markdown.dart';
import '../../domain/entities/note_type.dart';
import '../../domain/usecases/discard_note_draft.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/get_note_draft.dart';
import '../../domain/usecases/save_new_note.dart';
import '../../domain/usecases/save_note_draft.dart';
import '../../domain/usecases/update_note.dart';
import '../../domain/usecases/validate_note.dart';

part 'note_form_event.dart';
part 'note_form_state.dart';

/// Writes a note and keeps what is typed as a draft until it is saved.
class NoteFormBloc extends Bloc<NoteFormEvent, NoteFormState> {
  NoteFormBloc({
    this.noteId,
    required this._getNote,
    required this._saveNewNote,
    required this._updateNote,
    required this._validateNote,
    required this._getDraft,
    required this._saveDraft,
    required this._discardDraft,
  }) : super(const NoteFormLoadingState()) {
    on<NoteFormStartedEvent>(_onStarted);
    on<NoteFormTitleChangedEvent>(
      (event, emit) => _edit(
        emit,
        (draft) => draft.copyWith(title: NoteDraft.limitTitle(event.title)),
      ),
    );
    on<NoteFormBodyChangedEvent>(
      (event, emit) => _edit(emit, (draft) => draft.copyWith(body: event.body)),
    );
    on<NoteFormTypeChangedEvent>(
      (event, emit) => _edit(emit, (draft) => draft.copyWith(type: event.type)),
    );
    on<NoteFormTagAddedEvent>(
      (event, emit) => _edit(emit, (draft) => draft.withTag(event.tag)),
    );
    on<NoteFormTagRemovedEvent>(
      (event, emit) => _edit(emit, (draft) => draft.withoutTag(event.tag)),
    );
    on<NoteFormModeChangedEvent>(_onModeChanged);
    on<NoteFormFormatAppliedEvent>(_onFormatApplied);
    on<NoteFormFlushDraftRequestedEvent>((_, _) => _persistDraft());
    on<NoteFormSaveRequestedEvent>(_onSaveRequested);
    on<NoteFormDiscardRequestedEvent>(_onDiscardRequested);
  }

  /// The note being edited; null when writing a new one.
  final int? noteId;
  final GetNote _getNote;
  final SaveNewNote _saveNewNote;
  final UpdateNote _updateNote;
  final ValidateNote _validateNote;
  final GetNoteDraft _getDraft;
  final SaveNoteDraft _saveDraft;
  final DiscardNoteDraft _discardDraft;

  Future<void>? _draftWrites;
  bool _writeAgain = false;
  bool _isFinished = false;
  bool _isDraftReadable = true;

  Future<void> _onStarted(
    NoteFormStartedEvent event,
    Emitter<NoteFormState> emit,
  ) async {
    final id = noteId;
    if (id == null) return _startNew(emit);
    await _startEdit(id, emit);
  }

  Future<void> _startNew(Emitter<NoteFormState> emit) async {
    final stored = await _getDraft(NoteDraft.newDraftKey);
    final draft = switch (stored) {
      Success(:final value) => value ?? const NoteDraft(),
      Failed() => const NoteDraft(),
    };
    // A stored draft that could not be read is never written over.
    _isDraftReadable = stored is Success;
    emit(NoteFormEditingState(draft: draft, isNew: true));
  }

  Future<void> _startEdit(int id, Emitter<NoteFormState> emit) async {
    emit(const NoteFormLoadingState());
    final key = NoteDraft.editDraftKey(id);
    switch (await _getNote(id)) {
      case Success(:final value):
        final opening = NoteDraft.of(value);
        final stored = await _getDraft(key);
        _isDraftReadable = stored is Success;
        final draft = switch (stored) {
          Success(:final value) => value ?? opening,
          Failed() => opening,
        };
        emit(
          NoteFormEditingState(draft: draft, isNew: false, opening: opening),
        );
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        _isFinished = true;
        await _discardDraft(key);
        emit(const NoteFormNotFoundState());
      case Failed(:final failure):
        emit(
          NoteFormLoadErrorState(
            message: failure.kind.name,
            exception: failure.exception,
            stackTrace: failure.stackTrace,
          ),
        );
    }
  }

  void _edit(
    Emitter<NoteFormState> emit,
    NoteDraft Function(NoteDraft draft) change,
  ) {
    final current = state;
    if (current is! NoteFormEditingState || current.isSaving) return;
    emit(
      current.copyWith(
        draft: change(current.draft),
        showEmptyError: false,
        clearSaveFailure: true,
      ),
    );
    _persistDraft();
  }

  void _onModeChanged(
    NoteFormModeChangedEvent event,
    Emitter<NoteFormState> emit,
  ) {
    final current = state;
    if (current is NoteFormEditingState) {
      emit(current.copyWith(mode: event.mode));
    }
  }

  void _onFormatApplied(
    NoteFormFormatAppliedEvent event,
    Emitter<NoteFormState> emit,
  ) {
    final current = state;
    if (current is! NoteFormEditingState || current.isSaving) return;
    final url = event.linkUrl;
    final text = current.draft.body;
    final edit = url == null
        ? NoteMarkdown.applyFormat(
            text: text,
            selectionStart: event.selectionStart,
            selectionEnd: event.selectionEnd,
            action: event.action,
          )
        : NoteMarkdown.insertLink(
            text: text,
            selectionStart: event.selectionStart,
            selectionEnd: event.selectionEnd,
            url: url,
            label: event.linkLabel,
          );
    emit(
      current.copyWith(
        draft: current.draft.copyWith(body: edit.text),
        selectionStart: edit.selectionStart,
        selectionEnd: edit.selectionEnd,
        formatRevision: current.formatRevision + 1,
        showEmptyError: false,
      ),
    );
    _persistDraft();
  }

  Future<void> _onSaveRequested(
    NoteFormSaveRequestedEvent event,
    Emitter<NoteFormState> emit,
  ) async {
    final current = state;
    if (current is! NoteFormEditingState || current.isSaving) return;
    if (!current.isNew && !current.hasChanges) {
      return _leaveWithoutSaving(emit);
    }
    if (_validateNote(current.draft).isNotEmpty) {
      emit(
        current.copyWith(
          showEmptyError: true,
          rejectedSaveCount: current.rejectedSaveCount + 1,
        ),
      );
      return;
    }
    emit(current.copyWith(isSaving: true, clearSaveFailure: true));
    await _draftWrites;
    // No draft write may land after the note is stored.
    _isFinished = true;
    final id = noteId;
    final result = id == null
        ? await _saveNewNote(current.draft)
        : await _updateNote(id, current.draft);
    switch (result) {
      case Success():
        emit(NoteFormSavedState(noteId: id));
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const NoteFormNotFoundState());
      case Failed(:final failure):
        _isFinished = false;
        final latest = state;
        if (latest is NoteFormEditingState) {
          emit(
            latest.copyWith(
              isSaving: false,
              saveFailure: failure.kind,
              saveFailureCount: latest.saveFailureCount + 1,
            ),
          );
        }
    }
  }

  Future<void> _onDiscardRequested(
    NoteFormDiscardRequestedEvent event,
    Emitter<NoteFormState> emit,
  ) async {
    _isFinished = true;
    await _draftWrites;
    await _discardDraft(_draftKey);
    emit(NoteFormDiscardedState(returnNoteId: noteId));
  }

  /// Nothing differs from the saved note, so there is nothing to write.
  Future<void> _leaveWithoutSaving(Emitter<NoteFormState> emit) async {
    _isFinished = true;
    await _draftWrites;
    await _discardDraft(_draftKey);
    emit(NoteFormDiscardedState(returnNoteId: noteId));
  }

  String get _draftKey =>
      noteId == null ? NoteDraft.newDraftKey : NoteDraft.editDraftKey(noteId!);

  /// Writes the latest draft, one write at a time; edits that arrive during a
  /// write are folded into one more write afterwards.
  Future<void> _persistDraft() {
    if (_isFinished || isClosed || !_isDraftReadable) return Future.value();
    if (_draftWrites != null) {
      _writeAgain = true;
      return _draftWrites!;
    }
    return _draftWrites = _writeDraftsUntilCurrent().whenComplete(
      () => _draftWrites = null,
    );
  }

  Future<void> _writeDraftsUntilCurrent() async {
    do {
      _writeAgain = false;
      final current = state;
      if (current is! NoteFormEditingState) return;
      if (current.hasChanges) {
        await _saveDraft(current.draft);
      } else {
        await _discardDraft(current.draft.draftKey);
      }
    } while (_writeAgain && !_isFinished && !isClosed);
  }

  @override
  Future<void> close() {
    _isFinished = true;
    return super.close();
  }
}
