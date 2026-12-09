part of 'note_form_bloc.dart';

enum NoteEditorMode { write, preview }

sealed class NoteFormState extends Equatable {
  const NoteFormState();

  @override
  List<Object?> get props => [];
}

final class NoteFormLoadingState extends NoteFormState {
  const NoteFormLoadingState();
}

final class NoteFormEditingState extends NoteFormState {
  const NoteFormEditingState({
    required this.draft,
    required this.isNew,
    this.opening,
    this.mode = NoteEditorMode.write,
    this.selectionStart,
    this.selectionEnd,
    this.formatRevision = 0,
    this.showEmptyError = false,
    this.rejectedSaveCount = 0,
    this.isSaving = false,
    this.saveFailure,
    this.saveFailureCount = 0,
  });

  final NoteDraft draft;
  final bool isNew;

  /// The saved values being edited; null for a new note.
  final NoteDraft? opening;
  final NoteEditorMode mode;
  final int? selectionStart;
  final int? selectionEnd;
  final int formatRevision;
  final bool showEmptyError;
  final int rejectedSaveCount;
  final bool isSaving;
  final FailureKind? saveFailure;
  final int saveFailureCount;

  bool get hasContent => draft.hasContent;

  /// Whether leaving would lose something: a new note with content, or an
  /// edit that differs from the saved note.
  bool get hasChanges => isNew ? hasContent : draft != opening;

  NoteFormEditingState copyWith({
    NoteDraft? draft,
    NoteEditorMode? mode,
    int? selectionStart,
    int? selectionEnd,
    int? formatRevision,
    bool? showEmptyError,
    int? rejectedSaveCount,
    bool? isSaving,
    FailureKind? saveFailure,
    bool clearSaveFailure = false,
    int? saveFailureCount,
  }) => NoteFormEditingState(
    draft: draft ?? this.draft,
    isNew: isNew,
    opening: opening,
    mode: mode ?? this.mode,
    selectionStart: selectionStart ?? this.selectionStart,
    selectionEnd: selectionEnd ?? this.selectionEnd,
    formatRevision: formatRevision ?? this.formatRevision,
    showEmptyError: showEmptyError ?? this.showEmptyError,
    rejectedSaveCount: rejectedSaveCount ?? this.rejectedSaveCount,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: clearSaveFailure ? null : (saveFailure ?? this.saveFailure),
    saveFailureCount: saveFailureCount ?? this.saveFailureCount,
  );

  @override
  List<Object?> get props => [
    draft,
    isNew,
    opening,
    mode,
    selectionStart,
    selectionEnd,
    formatRevision,
    showEmptyError,
    rejectedSaveCount,
    isSaving,
    saveFailure,
    saveFailureCount,
  ];
}

final class NoteFormSavedState extends NoteFormState {
  const NoteFormSavedState({this.noteId});

  /// The edited note; null for a new one.
  final int? noteId;

  @override
  List<Object?> get props => [noteId];
}

final class NoteFormDiscardedState extends NoteFormState {
  const NoteFormDiscardedState({this.returnNoteId});

  /// The note to go back to after leaving an edit; null for a new note.
  final int? returnNoteId;

  @override
  List<Object?> get props => [returnNoteId];
}

final class NoteFormNotFoundState extends NoteFormState {
  const NoteFormNotFoundState();
}

final class NoteFormLoadErrorState extends NoteFormState {
  const NoteFormLoadErrorState({
    required this.message,
    this.exception,
    this.stackTrace,
  });

  /// Localization key of the failure; the UI translates it.
  final String message;
  final Object? exception;
  final StackTrace? stackTrace;

  @override
  List<Object?> get props => [message, exception];
}
