import 'dart:async';

import '../../../../core/result.dart';
import '../entities/indexed_entry.dart';
import '../repositories/entry_catalog.dart';

/// The index now, and again after every change to stored entries.
final class WatchEntryIndex {
  const WatchEntryIndex(this._catalog);

  final EntryCatalog _catalog;

  Stream<Result<List<IndexedEntry>>> call() {
    StreamSubscription<void>? changes;
    late final StreamController<Result<List<IndexedEntry>>> index;
    Future<void> emit() async {
      final latest = await _catalog.index();
      if (!index.isClosed) index.add(latest);
    }

    index = StreamController(
      onListen: () {
        changes = _catalog.changes.listen((_) => emit());
        emit();
      },
      onCancel: () => changes?.cancel(),
    );
    return index.stream;
  }
}
