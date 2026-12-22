import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/list_query/domain/entities/list_filters.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import '../../../../shared/list_query/domain/usecases/load_list_sort.dart';
import '../../../../shared/list_query/domain/usecases/save_list_sort.dart';
import '../../domain/entities/note.dart';
import '../../domain/entities/note_list_query.dart';
import '../../domain/entities/note_draft.dart';
import '../../domain/usecases/discard_note_draft.dart';
import '../../domain/usecases/get_active_note_draft.dart';
import '../../domain/usecases/load_notes.dart';
import '../../domain/usecases/set_note_favorite.dart';
import '../../domain/usecases/watch_note_drafts.dart';
import '../../domain/usecases/watch_notes.dart';

part 'notes_list_state.dart';

class NotesListCubit extends Cubit<NotesListState> {
  NotesListCubit({
    required this._loadNotes,
    required this._watchNotes,
    required this._setFavorite,
    required this._getActiveDraft,
    required this._watchDrafts,
    required this._discardDraft,
    this._loadSort,
    this._saveSort,
  }) : super(const NotesListInitialState());

  final LoadNotes _loadNotes;
  final WatchNotes _watchNotes;
  final SetNoteFavorite _setFavorite;
  final GetActiveNoteDraft _getActiveDraft;
  final WatchNoteDrafts _watchDrafts;
  final DiscardNoteDraft _discardDraft;
  final LoadListSort? _loadSort;
  final SaveListSort? _saveSort;
  bool _isSortRestored = false;

  /// Kept here so a search or sort chosen before the first read still applies.
  NoteListQuery _query = const NoteListQuery();
  final Set<int> _togglingIds = {};
  StreamSubscription<void>? _noteChanges;
  StreamSubscription<void>? _draftChanges;
  int _reads = 0;

  /// Reads the notes, and again after every change. Also the retry.
  Future<void> load() async {
    await _restoreSort();
    _noteChanges ??= _watchNotes().listen((_) => _read());
    _draftChanges ??= _watchDrafts().listen((_) => _read());
    if (state is! NotesListLoadedState) emit(const NotesListLoadingState());
    await _read();
  }

  /// Shows the notes whose title, text or tags contain [text].
  void search(String text) => _show(_query.copyWith(search: text));

  /// Takes the filters and sort from the sheet or from a removed chip; keeps
  /// the search.
  void applyFilters(ListFilters filters) =>
      _show(_query.copyWith(filters: filters));

  /// Drops filters and sort; keeps the search.
  void clearFilters() => _show(_query.withoutFilters());

  /// Drops filters, sort and the search.
  void clearAll() => _show(const NoteListQuery());

  /// The sort the owner chose last time, if this list has not been sorted yet.
  Future<void> _restoreSort() async {
    if (_isSortRestored) return;
    _isSortRestored = true;
    final saved = await _loadSort?.call(ListId.notes);
    if (saved != null && _query.sort == null) {
      _query = _query.copyWith(filters: _query.filters.withSort(saved));
    }
  }

  void _show(NoteListQuery query) {
    if (query.sort != _query.sort) {
      unawaited(_saveSort?.call(ListId.notes, query.sort));
    }
    _query = query;
    final current = state;
    if (current is NotesListLoadedState) emit(current.copyWith(query: _query));
  }

  /// Starts picking notes, with [id] as the first.
  void enterSelection(int id) {
    final current = state;
    if (current is NotesListLoadedState) {
      emit(current.copyWith(selectedIds: {id}));
    }
  }

  /// Adds or removes [id]; picking nothing ends the selection.
  void toggleSelection(int id) {
    final current = state;
    if (current is! NotesListLoadedState) return;
    final selected = {...current.selectedIds};
    if (!selected.remove(id)) selected.add(id);
    emit(current.copyWith(selectedIds: selected));
  }

  void exitSelection() {
    final current = state;
    if (current is NotesListLoadedState) {
      emit(current.copyWith(selectedIds: const {}));
    }
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite(int id) async {
    final current = state;
    if (current is! NotesListLoadedState || current.isSelecting) return;
    final note = current.notes.where((n) => n.id == id).firstOrNull;
    if (note == null || !_togglingIds.add(id)) return;
    final isFavorite = !note.isFavorite;
    emit(current.copyWith(notes: _withFavorite(current.notes, id, isFavorite)));
    final result = await _setFavorite(id, isFavorite: isFavorite);
    _togglingIds.remove(id);
    final latest = state;
    if (isClosed || result is! Failed || latest is! NotesListLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        notes: _withFavorite(latest.notes, id, !isFavorite),
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  /// A success reaches the screen through the drafts stream.
  Future<void> discardDraft(String draftKey) async {
    final result = await _discardDraft(draftKey);
    final current = state;
    if (isClosed || result is! Failed || current is! NotesListLoadedState) {
      return;
    }
    emit(current.copyWith(actionFailureCount: current.actionFailureCount + 1));
  }

  List<Note> _withFavorite(List<Note> notes, int id, bool isFavorite) => [
    for (final note in notes)
      note.id == id ? note.copyWith(isFavorite: isFavorite) : note,
  ];

  /// What is on screen stays until the new result arrives.
  Future<void> _read() async {
    final read = ++_reads;
    final notes = await _loadNotes();
    final draft = await _readActiveDraft();
    if (isClosed || read != _reads) return;
    emit(switch (notes) {
      Success(:final value) when value.isEmpty => NotesListEmptyState(
        activeDraft: draft,
      ),
      Success(:final value) => _loaded(value, draft),
      Failed(:final failure) => NotesListErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  Future<NoteDraft?> _readActiveDraft() async =>
      switch (await _getActiveDraft()) {
        Success(:final value) => value,
        Failed() => null,
      };

  NotesListLoadedState _loaded(List<Note> notes, NoteDraft? draft) {
    final current = state;
    return NotesListLoadedState(
      notes,
      activeDraft: draft,
      selectedIds: current is NotesListLoadedState
          ? _stillListed(current.selectedIds, notes)
          : const {},
      actionFailureCount: current is NotesListLoadedState
          ? current.actionFailureCount
          : 0,
      query: _query,
    );
  }

  Set<int> _stillListed(Set<int> selectedIds, List<Note> notes) {
    final listed = {for (final note in notes) note.id};
    return selectedIds.where(listed.contains).toSet();
  }

  @override
  Future<void> close() async {
    await _noteChanges?.cancel();
    await _draftChanges?.cancel();
    return super.close();
  }
}
