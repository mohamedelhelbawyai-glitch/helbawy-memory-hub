import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/settings/presentation/bloc/recently_deleted_cubit.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/recycle_bin/domain/entities/deleted_entry.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/delete_entry_permanently.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/load_deleted_entries.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/restore_deleted_entry.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/watch_deleted_entries.dart';

import '../../../../support/fake_recycle_bin.dart';
import '../../../../support/fakes.dart';

void main() {
  const note = EntryRef(EntryType.note, 1);
  const goal = EntryRef(EntryType.goal, 2);
  late FakeRecycleBin bin;
  late TestClock clock;
  late RecentlyDeletedCubit cubit;

  DeletedEntry deleted(EntryRef ref, String title) =>
      DeletedEntry(ref: ref, title: title, deletedAt: DateTime(2026, 12, 4, 9));

  setUp(() {
    bin = FakeRecycleBin()
      ..entries.addAll([deleted(note, 'Idea'), deleted(goal, 'Read')]);
    clock = TestClock();
    cubit = RecentlyDeletedCubit(
      loadDeleted: LoadDeletedEntries(bin),
      watchDeleted: WatchDeletedEntries(bin),
      restoreEntry: RestoreDeletedEntry(bin),
      deleteEntry: DeleteEntryPermanently(bin),
      clock: clock.call,
    );
    addTearDown(cubit.close);
  });

  RecentlyDeletedLoadedState loaded() =>
      cubit.state as RecentlyDeletedLoadedState;

  test('starts without reading', () {
    expect(cubit.state, isA<RecentlyDeletedInitialState>());
  });

  test('shows loading, then the deleted entries with days left', () async {
    final hold = bin.holdReads = Completer<void>();
    final reading = cubit.load();
    expect(cubit.state, isA<RecentlyDeletedLoadingState>());

    hold.complete();
    await reading;

    expect(loaded().entries.map((entry) => entry.title), ['Idea', 'Read']);
    expect(loaded().daysLeft(loaded().entries.first), 29);
  });

  test('nothing deleted is an empty list, not an error', () async {
    bin.entries.clear();

    await cubit.load();

    expect(loaded().isEmpty, isTrue);
  });

  test('an unreadable list is an error with the failure kind', () async {
    bin.isUnreadable = true;

    await cubit.load();

    final state = cubit.state as RecentlyDeletedErrorState;
    expect(state.message, 'storageUnreadable');
    expect(state.isRetryable, isTrue);
  });

  test('load again after an error reads again', () async {
    bin.isUnreadable = true;
    await cubit.load();
    bin.isUnreadable = false;

    await cubit.load();

    expect(cubit.state, isA<RecentlyDeletedLoadedState>());
  });

  test('restore removes the row and reports it', () async {
    await cubit.load();

    await cubit.restore(note);
    await pumpEventQueue();

    expect(bin.restored, [note]);
    expect(loaded().entries.map((entry) => entry.ref), [goal]);
    expect(loaded().outcome, RecentlyDeletedOutcome.restored);
  });

  test('delete permanently removes the row and reports it', () async {
    await cubit.load();

    await cubit.deletePermanently(goal);
    await pumpEventQueue();

    expect(bin.erased, [goal]);
    expect(loaded().entries.map((entry) => entry.ref), [note]);
    expect(loaded().outcome, RecentlyDeletedOutcome.purged);
  });

  test('every outcome is a new event even when it repeats', () async {
    await cubit.load();
    await cubit.restore(note);
    await pumpEventQueue();
    final first = loaded().outcomeCount;

    await cubit.restore(goal);
    await pumpEventQueue();

    expect(loaded().outcomeCount, greaterThan(first));
  });

  test('a failed action keeps the list and shows the banner', () async {
    await cubit.load();
    bin.restoreFailure = FailureKind.actionFailed;

    await cubit.restore(note);

    expect(loaded().entries, hasLength(2));
    expect(loaded().hasBanner, isTrue);
    expect(loaded().outcome, RecentlyDeletedOutcome.failed);
  });

  test('dismissBanner hides the banner', () async {
    await cubit.load();
    bin.purgeFailure = FailureKind.actionFailed;
    await cubit.deletePermanently(note);

    cubit.dismissBanner();

    expect(loaded().hasBanner, isFalse);
  });

  test('a change in stored entries reloads the list', () async {
    await cubit.load();
    bin.entries.add(deleted(const EntryRef(EntryType.certificate, 3), 'Cloud'));
    bin.notifyChanged();
    await pumpEventQueue();

    expect(loaded().entries, hasLength(3));
  });
}
