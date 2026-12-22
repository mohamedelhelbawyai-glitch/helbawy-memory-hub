import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/data/datasources/goal_local_datasource.dart';
import 'package:my_hub/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:my_hub/features/goals/domain/entities/goal_draft.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone_draft.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/local_data/domain/data_changes.dart';
import 'package:my_hub/shared/recycle_bin/data/repositories/deleted_entry_store.dart';
import 'package:my_hub/shared/recycle_bin/data/repositories/recycle_bin_impl.dart';

import '../../../support/fakes.dart';
import '../../../support/temp_storage.dart';

void main() {
  late AppDatabase database;
  late DataChanges bus;
  late GoalRepositoryImpl goals;
  late RecycleBinImpl bin;
  late TestClock clock;

  setUp(() {
    final storage = TempStorage();
    database = storage.database();
    bus = DataChanges();
    clock = TestClock();
    final cleanup = StartupCleanup(storage.files, database);
    goals = GoalRepositoryImpl(
      GoalLocalDatasource(database),
      cleanup,
      clock.call,
      changes: bus,
    );
    bin = RecycleBinImpl(DeletedEntryStore(database), cleanup, bus);
  });

  T value<T>(Result<T> result) => switch (result) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.kind}'),
  };

  const draft = GoalDraft(
    title: 'Read 24 books',
    whyItMatters: 'Focus',
    area: 'Personal',
    milestones: [
      GoalMilestoneDraft(key: 1, title: 'Book 1', isDone: true),
      GoalMilestoneDraft(key: 2, title: 'Book 2'),
    ],
    tags: ['books'],
    status: GoalStatus.inProgress,
    progress: 50,
  );

  test('a deleted goal waits in Recently Deleted and restores whole', () async {
    final id = value(await goals.create(draft));
    final before = value(await goals.find(id));
    await goals.delete(id);

    expect(value(await goals.list()), isEmpty);
    final listed = value(await bin.list());
    expect(listed.single.ref, EntryRef(EntryType.goal, id));
    expect(listed.single.title, 'Read 24 books');

    await bin.restore(EntryRef(EntryType.goal, id));

    expect(value(await bin.list()), isEmpty);
    final after = value(await goals.find(id));
    expect(after.milestones.map((milestone) => milestone.title), [
      'Book 1',
      'Book 2',
    ]);
    expect(after.tags, ['books']);
    expect(after.updatedAt, before.updatedAt);
    expect(after.progress, before.progress);
  });

  test('restoring tells the goal list to reload', () async {
    final id = value(await goals.create(draft));
    await goals.delete(id);
    var reloads = 0;
    final subscription = goals.changes.listen((_) => reloads++);

    await bin.restore(EntryRef(EntryType.goal, id));
    await Future<void>.delayed(Duration.zero);

    expect(reloads, 1);
    await subscription.cancel();
  });

  test('a goal erased for good never comes back', () async {
    final id = value(await goals.create(draft));
    await goals.delete(id);

    await bin.deletePermanently(EntryRef(EntryType.goal, id));

    expect(value(await bin.list()), isEmpty);
    expect(value(await goals.list()), isEmpty);
    final db = await database.open();
    expect(await db.query('goal_milestones'), isEmpty);
  });
}
