import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/entry_catalog/domain/entities/entry_group.dart';
import '../../../../shared/entry_catalog/domain/entities/indexed_entry.dart';
import '../../../../shared/entry_catalog/domain/usecases/search_entries.dart';
import '../../../../shared/entry_catalog/domain/usecases/watch_entry_index.dart';

part 'search_state.dart';

/// Search across every type: the text in, grouped hits out.
class SearchCubit extends Cubit<SearchState> {
  SearchCubit({required this._watchIndex, required this._searchEntries})
    : super(const SearchInitialState());

  final WatchEntryIndex _watchIndex;
  final SearchEntries _searchEntries;

  StreamSubscription<Result<List<IndexedEntry>>>? _index;
  List<IndexedEntry>? _entries;
  Failure? _failure;
  String _query = '';

  /// Starts reading the index, and keeps it current. Completes when the first
  /// result has arrived.
  Future<void> load() async {
    unawaited(_index?.cancel());
    final first = Completer<void>();
    _index = _watchIndex().listen((result) {
      _take(result);
      if (!first.isCompleted) first.complete();
    });
    await first.future;
  }

  /// Reads again after a failure.
  Future<void> retry() {
    _failure = null;
    _entries = null;
    _show();
    return load();
  }

  void changed(String text) {
    _query = text;
    _show();
  }

  void cleared() => changed('');

  void _take(Result<List<IndexedEntry>> result) {
    switch (result) {
      case Success(:final value):
        _entries = value;
        _failure = null;
      case Failed(:final failure):
        _failure = failure;
    }
    _show();
  }

  void _show() {
    if (isClosed) return;
    final failure = _failure;
    final entries = _entries;
    if (failure != null) {
      emit(
        SearchErrorState(
          message: failure.kind.name,
          exception: failure.exception,
          stackTrace: failure.stackTrace,
        ),
      );
    } else if (_query.trim().length < SearchEntries.minimumLength) {
      emit(const SearchInitialState());
    } else if (entries == null) {
      emit(const SearchLoadingState());
    } else {
      final groups = _searchEntries(entries, _query);
      emit(
        groups.isEmpty
            ? SearchEmptyState(_query)
            : SearchLoadedState(query: _query, groups: groups),
      );
    }
  }

  @override
  Future<void> close() async {
    await _index?.cancel();
    return super.close();
  }
}
