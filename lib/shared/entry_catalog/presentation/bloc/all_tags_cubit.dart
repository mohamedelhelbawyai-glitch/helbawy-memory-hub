import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/indexed_entry.dart';
import '../../domain/usecases/all_tags.dart';
import '../../domain/usecases/watch_entry_index.dart';

/// The tags in use across every type, for the suggestions of a Tags field.
/// They are only a convenience: a failed read keeps the last tags.
class AllTagsCubit extends Cubit<List<String>> {
  AllTagsCubit({required this._watchIndex, required this._allTags})
    : super(const []);

  final WatchEntryIndex _watchIndex;
  final AllTags _allTags;
  StreamSubscription<Result<List<IndexedEntry>>>? _index;

  void load() {
    _index ??= _watchIndex().listen((result) {
      if (isClosed) return;
      if (result case Success(:final value)) emit(_allTags(value));
    });
  }

  @override
  Future<void> close() async {
    unawaited(_index?.cancel());
    return super.close();
  }
}
