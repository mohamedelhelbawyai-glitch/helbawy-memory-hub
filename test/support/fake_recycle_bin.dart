import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/recycle_bin/domain/entities/deleted_entry.dart';
import 'package:my_hub/shared/recycle_bin/domain/repositories/recycle_bin.dart';

class FakeRecycleBin implements RecycleBin {
  final entries = <DeletedEntry>[];
  final restored = <EntryRef>[];
  final erased = <EntryRef>[];

  bool isUnreadable = false;
  FailureKind? restoreFailure;
  FailureKind? purgeFailure;
  Completer<void>? holdReads;

  final _changes = StreamController<void>.broadcast();

  void notifyChanged() => _changes.add(null);

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<Result<List<DeletedEntry>>> list() async {
    await holdReads?.future;
    if (isUnreadable) {
      return const Failed(Failure(FailureKind.storageUnreadable));
    }
    return Success(List.of(entries));
  }

  @override
  Future<Result<void>> restore(EntryRef ref) async {
    if (restoreFailure case final kind?) return Failed(Failure(kind));
    restored.add(ref);
    entries.removeWhere((entry) => entry.ref == ref);
    notifyChanged();
    return const Success(null);
  }

  @override
  Future<Result<void>> deletePermanently(EntryRef ref) async {
    if (purgeFailure case final kind?) return Failed(Failure(kind));
    erased.add(ref);
    entries.removeWhere((entry) => entry.ref == ref);
    notifyChanged();
    return const Success(null);
  }
}
