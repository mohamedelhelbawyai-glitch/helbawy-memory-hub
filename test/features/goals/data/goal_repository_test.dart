import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/data/datasources/goal_local_datasource.dart';
import 'package:my_hub/features/goals/data/repositories/goal_count_impl.dart';
import 'package:my_hub/features/goals/data/repositories/goal_repository_impl.dart';
import 'package:my_hub/features/goals/data/repositories/goals_in_progress_impl.dart';
import 'package:my_hub/features/goals/domain/entities/goal_draft.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone_draft.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';

import '../../../support/fakes.dart';
import '../../../support/temp_storage.dart';

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late TestClock clock;
  late GoalRepositoryImpl repository;

  GoalRepositoryImpl build(AppDatabase db) => GoalRepositoryImpl(
    GoalLocalDatasource(db),
    StartupCleanup(storage.files, db),
    clock.call,
  );

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    clock = TestClock();
    repository = build(database);
  });

  T value<T>(Result<T> result) => switch (result) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.kind}: ${failure.exception}'),
  };

  Matcher failsWith(FailureKind kind) => isA<Failed<Object?>>().having(
    (failed) => failed.failure.kind,
    'kind',
    kind,
  );

  const reading = GoalDraft(
    title: 'Read 24 books',
    whyItMatters: 'Focus',
    area: 'Personal',
    milestones: [
      GoalMilestoneDraft(key: 1, title: 'Book 1', isDone: true),
      GoalMilestoneDraft(key: 2, title: 'Book 2'),
    ],
    tags: ['books', 'habits'],
    status: GoalStatus.inProgress,
    progress: 50,
  );

  test(
    'create keeps every field, milestones and tags in order after reopen',
    () async {
      final id = value(
        await repository.create(reading.withTargetDate(DateTime(2027, 1, 31))),
      );
      await database.close();
      repository = build(storage.database());

      final goal = value(await repository.find(id));
      expect(goal.title, 'Read 24 books');
      expect(goal.whyItMatters, 'Focus');
      expect(goal.area, 'Personal');
      expect(goal.targetDate, DateTime(2027, 1, 31));
      expect(goal.status, GoalStatus.inProgress);
      expect(goal.progress, 50);
      expect(goal.completedAt, isNull);
      expect(goal.isFavorite, isFalse);
      expect(
        goal.milestones.map((m) => (m.title, m.isDone)),
        equals([('Book 1', true), ('Book 2', false)]),
      );
      expect(goal.tags, ['books', 'habits']);
      expect(goal.createdAt, clock.now);
      expect(goal.updatedAt, clock.now);
    },
  );

  test('empty optional text is stored as null', () async {
    final id = value(await repository.create(const GoalDraft(title: 'Run')));
    final goal = value(await repository.find(id));
    expect(goal.whyItMatters, isNull);
    expect(goal.area, isNull);
    expect(goal.targetDate, isNull);
    expect(goal.status, GoalStatus.planned);
    expect(goal.progress, 0);
  });

  test('list orders by updatedAt, then createdAt, then id', () async {
    final id1 = value(await repository.create(const GoalDraft(title: 'first')));
    value(await repository.create(const GoalDraft(title: 'second')));
    clock.advance(const Duration(seconds: 1));
    value(await repository.create(const GoalDraft(title: 'third')));
    clock.advance(const Duration(seconds: 1));
    value(
      await repository.update(id1, const GoalDraft(title: 'first-updated')),
    );

    final titles = value(await repository.list()).map((g) => g.title).toList();
    expect(titles, equals(['first-updated', 'third', 'second']));
    expect(value(await repository.count()), 3);
  });

  test('find fails with notFound for an absent or deleted goal', () async {
    expect(await repository.find(99), failsWith(FailureKind.notFound));
    final id = value(await repository.create(const GoalDraft(title: 'Gone')));
    await repository.delete(id);
    expect(await repository.find(id), failsWith(FailureKind.notFound));
  });

  test('update replaces fields, milestones and tags and keeps createdAt and favorite', () async {
    final id = value(await repository.create(reading));
    await repository.setFavorite(id, isFavorite: true);
    clock.advance(const Duration(hours: 1));
    await repository.update(
      id,
      const GoalDraft(
        title: 'Read 30 books',
        milestones: [GoalMilestoneDraft(key: 2, title: 'Book 2', isDone: true)],
        tags: ['reading'],
        status: GoalStatus.inProgress,
        progress: 100,
      ),
    );
    final goal = value(await repository.find(id));
    expect(goal.title, 'Read 30 books');
    expect(goal.area, isNull);
    expect(goal.milestones.map((m) => m.title), equals(['Book 2']));
    expect(goal.milestones.single.isDone, isTrue);
    expect(goal.tags, ['reading']);
    expect(goal.progress, 100);
    expect(goal.isFavorite, isTrue);
    expect(goal.createdAt, DateTime(2026, 12, 5, 12));
    expect(goal.updatedAt, clock.now);
  });

  test('update sets, keeps and clears the completion date', () async {
    final id = value(await repository.create(const GoalDraft(title: 'Run')));
    clock.advance(const Duration(hours: 1));
    await repository.update(
      id,
      const GoalDraft(title: 'Run', status: GoalStatus.done, progress: 100),
    );
    final doneAt = clock.now;
    expect(value(await repository.find(id)).completedAt, doneAt);
    clock.advance(const Duration(hours: 1));
    await repository.update(
      id,
      const GoalDraft(title: 'Run far', status: GoalStatus.done, progress: 100),
    );
    expect(value(await repository.find(id)).completedAt, doneAt);
    await repository.update(
      id,
      const GoalDraft(title: 'Run', status: GoalStatus.abandoned),
    );
    expect(value(await repository.find(id)).completedAt, isNull);
  });

  test('update of a deleted goal fails with notFound', () async {
    final id = value(await repository.create(const GoalDraft(title: 'x')));
    await repository.delete(id);
    expect(
      await repository.update(id, const GoalDraft(title: 'x')),
      failsWith(FailureKind.notFound),
    );
  });

  test(
    'saveTracking stores progress, status and ticks and sets updatedAt',
    () async {
      final id = value(await repository.create(reading));
      clock.advance(const Duration(minutes: 1));
      final goal = value(await repository.find(id));
      await repository.saveTracking(
        goal.withMilestoneDone(goal.milestones.last.id, isDone: true),
      );
      final saved = value(await repository.find(id));
      expect(saved.progress, 100);
      expect(saved.milestones.every((m) => m.isDone), isTrue);
      expect(saved.updatedAt, clock.now);
    },
  );

  test(
    'markDone sets Done and the completion date, and does nothing when Done',
    () async {
      final id = value(await repository.create(const GoalDraft(title: 'Run')));
      clock.advance(const Duration(minutes: 1));
      await repository.markDone(id);
      final done = value(await repository.find(id));
      expect(done.status, GoalStatus.done);
      expect(done.completedAt, clock.now);
      expect(done.updatedAt, clock.now);
      clock.advance(const Duration(minutes: 1));
      await repository.markDone(id);
      expect(value(await repository.find(id)), done);
      expect(await repository.markDone(99), failsWith(FailureKind.notFound));
    },
  );

  test('setFavorite keeps updatedAt', () async {
    final id = value(await repository.create(const GoalDraft(title: 'x')));
    final before = value(await repository.find(id)).updatedAt;
    clock.advance(const Duration(hours: 2));
    await repository.setFavorite(id, isFavorite: true);
    final starred = value(await repository.find(id));
    expect(starred.isFavorite, isTrue);
    expect(starred.updatedAt, before);
    expect(
      await repository.setFavorite(99, isFavorite: true),
      failsWith(FailureKind.notFound),
    );
  });

  test('delete hides the goal from list, count and in-progress', () async {
    final id = value(await repository.create(reading));
    value(await repository.delete(id));
    expect(value(await repository.list()), isEmpty);
    expect(value(await repository.count()), 0);
    expect(value(await repository.listInProgress(limit: 3)), isEmpty);
    expect(await repository.delete(id), failsWith(FailureKind.notFound));
  });

  test('restore brings every value back unchanged', () async {
    final id = value(await repository.create(reading));
    value(await repository.setFavorite(id, isFavorite: true));
    final before = value(await repository.find(id));
    clock.advance(const Duration(minutes: 5));
    value(await repository.delete(id));
    value(await repository.restore(id));
    expect(value(await repository.find(id)), before);
    expect(await repository.restore(id), failsWith(FailureKind.notFound));
  });

  test(
    'listInProgress returns at most the limit, newest updated first',
    () async {
      for (final title in ['a', 'b', 'c', 'd']) {
        await repository.create(
          GoalDraft(title: title, status: GoalStatus.inProgress, progress: 10),
        );
        clock.advance(const Duration(seconds: 1));
      }
      await repository.create(const GoalDraft(title: 'planned'));
      expect(
        value(await repository.listInProgress(limit: 3))
            .map((goal) => goal.title),
        ['d', 'c', 'b'],
      );
    },
  );

  test('SQLITE_FULL and ENOSPC map to storageFull, other write errors to saveFailed', () async {
    final db = await database.open();
    final pages = (await db.rawQuery('PRAGMA page_count')).single.values.single;
    await db.rawQuery('PRAGMA max_page_count = $pages');

    expect(
      await repository.create(
        GoalDraft(title: 'Huge', whyItMatters: 'x' * 200000),
      ),
      failsWith(FailureKind.storageFull),
    );

    await db.rawQuery('PRAGMA max_page_count = 1073741823');
    await db.execute(
      'CREATE TRIGGER abort_goals BEFORE INSERT ON goals '
      "BEGIN SELECT RAISE(ABORT, 'broken'); END",
    );

    expect(
      await repository.create(const GoalDraft(title: 'Fail')),
      failsWith(FailureKind.saveFailed),
    );

    final fullDisk = GoalRepositoryImpl(
      _FullDiskDatasource(database),
      StartupCleanup(storage.files, database),
      clock.call,
    );
    expect(
      await fullDisk.create(const GoalDraft(title: 'Disk')),
      failsWith(FailureKind.storageFull),
    );
  });

  test('a damaged database maps reads to storageUnreadable', () async {
    await repository.create(const GoalDraft(title: 'Kept'));
    await database.close();
    storage.databaseFile.writeAsStringSync('garbage ' * 200);
    repository = build(storage.database());

    expect(await repository.list(), failsWith(FailureKind.storageUnreadable));
    expect(await repository.count(), failsWith(FailureKind.storageUnreadable));
    expect(await repository.find(1), failsWith(FailureKind.storageUnreadable));
  });

  test('GoalCountImpl.watch emits now and after each change', () async {
    final counts = <int>[];
    final sub = GoalCountImpl(repository)
        .watch()
        .listen((result) => counts.add(value(result)));
    addTearDown(sub.cancel);

    Future<void> reaches(int length) async {
      while (counts.length < length) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    await reaches(1);
    final id = value(await repository.create(const GoalDraft(title: 'One')));
    await reaches(2);
    await repository.delete(id);
    await reaches(3);
    await repository.restore(id);
    await reaches(4);

    expect(counts, [0, 1, 0, 1]);
  });

  test('GoalsInProgressImpl.watch emits now and after each change', () async {
    final lists = <List<String>>[];
    final sub = GoalsInProgressImpl(repository)
        .watch(limit: 3)
        .listen(
          (result) => lists.add([for (final goal in value(result)) goal.title]),
        );
    addTearDown(sub.cancel);

    Future<void> reaches(int length) async {
      while (lists.length < length) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    await reaches(1);
    final id = value(await repository.create(reading));
    await reaches(2);
    value(
      await GoalsInProgressImpl(repository).setFavorite(id, isFavorite: true),
    );
    await reaches(3);
    expect(lists, [
      [],
      ['Read 24 books'],
      ['Read 24 books'],
    ]);
  });
}

final class _FullDiskDatasource extends GoalLocalDatasource {
  _FullDiskDatasource(super.database);

  @override
  Future<int> insert(GoalDraft draft, {required DateTime now}) =>
      throw const FileSystemException('full', 'db', OSError('No space', 28));
}
