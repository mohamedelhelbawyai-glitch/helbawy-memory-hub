import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/repositories/entry_catalog.dart';

class FakeEntryCatalog implements EntryCatalog {
  final entries = <IndexedEntry>[];
  bool isUnreadable = false;
  int reads = 0;

  final _changes = StreamController<void>.broadcast();

  void notifyChanged() => _changes.add(null);

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<List<IndexedEntry>>> index() async {
    reads++;
    if (isUnreadable) {
      return const Failed(Failure(FailureKind.storageUnreadable));
    }
    return Success(List.of(entries));
  }
}
