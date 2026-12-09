part of 'note_form_bloc.dart';

sealed class NoteFormEvent {
  const NoteFormEvent();
}

/// Indicates that the note form has been started.
final class NoteFormStartedEvent extends NoteFormEvent {
  const NoteFormStartedEvent();
}

/// Indicates that the note title has changed.
final class NoteFormTitleChangedEvent extends NoteFormEvent {
  const NoteFormTitleChangedEvent(this.title);

  final String title;
}

/// Indicates that the note body has changed.
final class NoteFormBodyChangedEvent extends NoteFormEvent {
  const NoteFormBodyChangedEvent(this.body);

  final String body;
}

/// Indicates that the note type has changed.
final class NoteFormTypeChangedEvent extends NoteFormEvent {
  const NoteFormTypeChangedEvent(this.type);

  final NoteType type;
}

/// Indicates that a tag has been added to the note.
final class NoteFormTagAddedEvent extends NoteFormEvent {
  const NoteFormTagAddedEvent(this.tag);

  final String tag;
}

/// Indicates that a tag has been removed from the note.
final class NoteFormTagRemovedEvent extends NoteFormEvent {
  const NoteFormTagRemovedEvent(this.tag);

  final String tag;
}

/// Indicates that the editor mode has changed.
final class NoteFormModeChangedEvent extends NoteFormEvent {
  const NoteFormModeChangedEvent(this.mode);

  final NoteEditorMode mode;
}

/// Indicates that a format action has been applied to the selection.
final class NoteFormFormatAppliedEvent extends NoteFormEvent {
  const NoteFormFormatAppliedEvent({
    required this.action,
    required this.selectionStart,
    required this.selectionEnd,
    this.linkUrl,
    this.linkLabel,
  });

  final NoteFormatAction action;
  final int selectionStart;
  final int selectionEnd;
  final String? linkUrl;
  final String? linkLabel;
}

/// Indicates that the user requested to flush the draft.
final class NoteFormFlushDraftRequestedEvent extends NoteFormEvent {
  const NoteFormFlushDraftRequestedEvent();
}

/// Indicates that the user requested to save the note.
final class NoteFormSaveRequestedEvent extends NoteFormEvent {
  const NoteFormSaveRequestedEvent();
}

/// Indicates that the user requested to discard the note.
final class NoteFormDiscardRequestedEvent extends NoteFormEvent {
  const NoteFormDiscardRequestedEvent();
}
