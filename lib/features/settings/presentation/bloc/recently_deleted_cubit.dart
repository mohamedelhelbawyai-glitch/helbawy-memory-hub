import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/entry_catalog/domain/entities/entry_ref.dart';
import '../../../../shared/recycle_bin/domain/entities/deleted_entry.dart';
import '../../../../shared/recycle_bin/domain/usecases/delete_entry_permanently.dart';
import '../../../../shared/recycle_bin/domain/usecases/load_deleted_entries.dart';
import '../../../../shared/recycle_bin/domain/usecases/restore_deleted_entry.dart';
import '../../../../shared/recycle_bin/domain/usecases/watch_deleted_entries.dart';

part 'recently_deleted_state.dart';

/// Settings > Recently Deleted: the list, Restore and Delete permanently.
class RecentlyDeletedCubit extends Cubit<RecentlyDeletedState> {
  RecentlyDeletedCubit({
    required this._loadDeleted,
    required this._watchDeleted,
    required this._restoreEntry,
    required this._deleteEntry,
    required this._clock,
  }) : super(const RecentlyDeletedInitialState());

  final LoadDeletedEntries _loadDeleted;
  final WatchDeletedEntries _watchDeleted;
  final RestoreDeletedEntry _restoreEntry;
  final DeleteEntryPermanently _deleteEntry;
  final Clock _clock;

  StreamSubscription<void>? _changes;
  int _reads = 0;

  /// Reads the list, and again after every change. Also the retry.
  Future<void> load() async {
    _changes ??= _watchDeleted().listen((_) => _read());
    if (state is! RecentlyDeletedLoadedState) {
      emit(const RecentlyDeletedLoadingState());
    }
    await _read();
  }

  Future<void> restore(EntryRef ref) async =>
      _report(await _restoreEntry(ref), RecentlyDeletedOutcome.restored);

  Future<void> deletePermanently(EntryRef ref) async =>
      _report(await _deleteEntry(ref), RecentlyDeletedOutcome.purged);

  void dismissBanner() {
    final current = state;
    if (current is RecentlyDeletedLoadedState) {
      emit(current.copyWith(hasBanner: false));
    }
  }

  void _report(Result<void> result, RecentlyDeletedOutcome success) {
    final current = state;
    if (isClosed || current is! RecentlyDeletedLoadedState) return;
    final failed = result is Failed;
    emit(
      current.copyWith(
        hasBanner: failed || current.hasBanner,
        outcome: failed ? RecentlyDeletedOutcome.failed : success,
        outcomeCount: current.outcomeCount + 1,
      ),
    );
  }

  /// What is on screen stays until the new result arrives.
  Future<void> _read() async {
    final read = ++_reads;
    final entries = await _loadDeleted();
    if (isClosed || read != _reads) return;
    final current = state;
    emit(switch (entries) {
      Success(:final value) =>
        current is RecentlyDeletedLoadedState
            ? current.copyWith(entries: value, now: _clock())
            : RecentlyDeletedLoadedState(entries: value, now: _clock()),
      Failed(:final failure) => RecentlyDeletedErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
