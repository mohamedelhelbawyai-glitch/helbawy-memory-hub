import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/entry_catalog/domain/entities/indexed_entry.dart';
import '../../../../shared/entry_catalog/domain/usecases/find_entries_by_tag.dart';
import '../../../../shared/entry_catalog/domain/usecases/watch_entry_index.dart';
import 'search_cubit.dart';

/// Every entry with one tag, across all types. It shows the same states as
/// Search, with the tag as the query.
class TagResultsCubit extends Cubit<SearchState> {
  TagResultsCubit(
    this.tag, {
    required this._watchIndex,
    required this._findByTag,
  }) : super(const SearchLoadingState());

  final String tag;
  final WatchEntryIndex _watchIndex;
  final FindEntriesByTag _findByTag;

  StreamSubscription<Result<List<IndexedEntry>>>? _index;

  /// Reads the entries and follows changes. Completes with the first result.
  Future<void> load() async {
    unawaited(_index?.cancel());
    final first = Completer<void>();
    _index = _watchIndex().listen((result) {
      _show(result);
      if (!first.isCompleted) first.complete();
    });
    await first.future;
  }

  Future<void> retry() {
    emit(const SearchLoadingState());
    return load();
  }

  void _show(Result<List<IndexedEntry>> result) {
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => _groupsOf(value),
      Failed(:final failure) => SearchErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  SearchState _groupsOf(List<IndexedEntry> index) {
    final groups = _findByTag(index, tag);
    return groups.isEmpty
        ? SearchEmptyState(tag)
        : SearchLoadedState(query: tag, groups: groups);
  }

  @override
  Future<void> close() async {
    unawaited(_index?.cancel());
    return super.close();
  }
}
