part of 'note_detail_cubit.dart';

enum NoteDetailAction { favorite, openLink }

sealed class NoteDetailState extends Equatable {
  const NoteDetailState();

  @override
  List<Object?> get props => [];
}

final class NoteDetailInitialState extends NoteDetailState {
  const NoteDetailInitialState();
}

final class NoteDetailLoadingState extends NoteDetailState {
  const NoteDetailLoadingState();
}

final class NoteDetailLoadedState extends NoteDetailState {
  const NoteDetailLoadedState(
    this.note, {
    this.failedAction,
    this.actionFailureCount = 0,
  });

  final Note note;
  final NoteDetailAction? failedAction;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  NoteDetailLoadedState copyWith({
    Note? note,
    NoteDetailAction? failedAction,
    int? actionFailureCount,
  }) => NoteDetailLoadedState(
    note ?? this.note,
    failedAction: failedAction ?? this.failedAction,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
  );

  @override
  List<Object?> get props => [note, failedAction, actionFailureCount];
}

final class NoteDetailNotFoundState extends NoteDetailState {
  const NoteDetailNotFoundState();
}

final class NoteDetailErrorState extends NoteDetailState {
  const NoteDetailErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  /// Localization key of the failure; the UI translates it.
  final String message;
  final int? code;
  final Object? exception;
  final StackTrace? stackTrace;
  final bool isRetryable;

  @override
  List<Object?> get props => [message, code, exception, isRetryable];
}
