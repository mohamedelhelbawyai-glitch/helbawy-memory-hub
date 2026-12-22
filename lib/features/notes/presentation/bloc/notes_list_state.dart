part of 'notes_list_cubit.dart';

sealed class NotesListState extends Equatable {
  const NotesListState();

  @override
  List<Object?> get props => [];
}

final class NotesListInitialState extends NotesListState {
  const NotesListInitialState();
}

final class NotesListLoadingState extends NotesListState {
  const NotesListLoadingState();
}

final class NotesListEmptyState extends NotesListState {
  const NotesListEmptyState({this.activeDraft});

  final NoteDraft? activeDraft;

  @override
  List<Object?> get props => [activeDraft];
}

final class NotesListLoadedState extends NotesListState {
  const NotesListLoadedState(
    this.notes, {
    this.activeDraft,
    this.selectedIds = const {},
    this.actionFailureCount = 0,
    this.query = const NoteListQuery(),
  });

  final List<Note> notes;
  final NoteListQuery query;
  final NoteDraft? activeDraft;
  final Set<int> selectedIds;
  final int actionFailureCount;

  bool get isSelecting => selectedIds.isNotEmpty;

  List<Note> get shown => query.select(notes);
  List<String> get allTags => NoteListQuery.tagsOf(notes);

  @override
  List<Object?> get props => [
    notes,
    activeDraft,
    selectedIds,
    actionFailureCount,
    query,
  ];

  NotesListLoadedState copyWith({
    List<Note>? notes,
    NoteDraft? activeDraft,
    bool clearActiveDraft = false,
    Set<int>? selectedIds,
    int? actionFailureCount,
    NoteListQuery? query,
  }) {
    return NotesListLoadedState(
      notes ?? this.notes,
      activeDraft: (clearActiveDraft && this.activeDraft != null)
          ? null
          : activeDraft ?? this.activeDraft,
      selectedIds: selectedIds ?? this.selectedIds,
      actionFailureCount: actionFailureCount ?? this.actionFailureCount,
      query: query ?? this.query,
    );
  }
}

final class NotesListErrorState extends NotesListState {
  const NotesListErrorState({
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
