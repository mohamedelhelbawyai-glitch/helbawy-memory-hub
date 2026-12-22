import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal.dart';
import 'package:my_hub/features/goals/domain/entities/goal_list_query.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';

import '../../../support/goal_fakes.dart' as fake;
import '../../../support/goal_query.dart';

Goal aGoal(
  int id, {
  String title = 'Goal',
  GoalStatus status = GoalStatus.inProgress,
  List<String> tags = const [],
  bool isFavorite = false,
  DateTime? targetDate,
  int updated = 1,
  int created = 1,
}) => Goal(
  id: id,
  title: title,
  whyItMatters: null,
  area: null,
  targetDate: targetDate,
  status: status,
  progress: 0,
  completedAt: status == GoalStatus.done ? DateTime(2026) : null,
  isFavorite: isFavorite,
  milestones: const [],
  tags: tags,
  createdAt: DateTime(2026, 1, created),
  updatedAt: DateTime(2026, 2, updated),
);

List<int> idsOf(List<Goal> goals) => goals.map((goal) => goal.id).toList();

void main() {
  test('shows only the selected tab', () {
    final goals = [aGoal(1), aGoal(2, status: GoalStatus.planned)];
    expect(idsOf(goalQuery().select(goals)), [1]);
    expect(idsOf(goalQuery(status: GoalStatus.planned).select(goals)), [2]);
  });

  test('search matches title or tag, ignoring case and surrounding spaces', () {
    final goals = [
      aGoal(1, title: 'Read Books'),
      aGoal(2, title: 'Run', tags: ['Fitness']),
      aGoal(3, title: 'Cook'),
    ];
    expect(idsOf(goalQuery(search: '  book ').select(goals)), [1]);
    expect(idsOf(goalQuery(search: 'FIT').select(goals)), [2]);
  });

  test('favorites only', () {
    final goals = [aGoal(1), aGoal(2, isFavorite: true)];
    expect(idsOf(goalQuery(favoritesOnly: true).select(goals)), [2]);
  });

  test('tags match any of the chosen ones', () {
    final goals = [
      aGoal(1, tags: ['a']),
      aGoal(2, tags: ['b']),
      aGoal(3, tags: ['c']),
    ];
    expect(idsOf(goalQuery(tags: {'a', 'b'}).select(goals)), [2, 1]);
  });

  test('recently updated first, ties by created then id', () {
    final goals = [
      aGoal(1, updated: 2),
      aGoal(2, updated: 3),
      aGoal(3, updated: 2, created: 5),
      aGoal(4, updated: 2, created: 5),
    ];
    expect(idsOf(goalQuery().select(goals)), [2, 4, 3, 1]);
  });

  test('title A to Z ignores case, ties by updated then id', () {
    final goals = [
      aGoal(1, title: 'beta'),
      aGoal(2, title: 'Alpha', updated: 1),
      aGoal(3, title: 'alpha', updated: 2),
    ];
    expect(idsOf(goalQuery(sort: sortTitleAToZ).select(goals)), [3, 2, 1]);
  });

  test('target date earliest first, no date last, ties by updated', () {
    final goals = [
      aGoal(1),
      aGoal(2, targetDate: DateTime(2027, 3, 1)),
      aGoal(3, targetDate: DateTime(2027, 1, 1), updated: 1),
      aGoal(4, targetDate: DateTime(2027, 1, 1), updated: 2),
    ];
    expect(idsOf(goalQuery(sort: sortTargetDate).select(goals)), [4, 3, 2, 1]);
  });

  test('countByStatus has every status and ignores search and filters', () {
    final goals = [aGoal(1), aGoal(2), aGoal(3, status: GoalStatus.done)];
    expect(GoalListQuery.countByStatus(goals), {
      GoalStatus.inProgress: 2,
      GoalStatus.planned: 0,
      GoalStatus.done: 1,
      GoalStatus.abandoned: 0,
    });
  });

  test('tagsOf is distinct and sorted ignoring case', () {
    final goals = [
      aGoal(1, tags: ['b', 'A']),
      aGoal(2, tags: ['b', 'c']),
    ];
    expect(GoalListQuery.tagsOf(goals), ['A', 'b', 'c']);
  });

  test('activeFilterCount counts favorites, each tag and a changed sort', () {
    expect(goalQuery().activeFilterCount, 0);
    expect(
      goalQuery(
        favoritesOnly: true,
        tags: {'a', 'b'},
        sort: sortTitleAToZ,
      ).activeFilterCount,
      4,
    );
  });

  test('withoutFilters keeps status and search', () {
    final query = goalQuery(
      status: GoalStatus.done,
      search: 'run',
      favoritesOnly: true,
      tags: {'a'},
      sort: sortTargetDate,
    );
    expect(
      query.withoutFilters(),
      goalQuery(status: GoalStatus.done, search: 'run'),
    );
  });

  test('cleared also empties the search', () {
    final query = goalQuery(
      status: GoalStatus.done,
      search: 'run',
      favoritesOnly: true,
      tags: {'a'},
      sort: sortTargetDate,
    );
    expect(query.cleared(), goalQuery(status: GoalStatus.done));
  });

  group('area filter and sort fields', () {
    final goals = [
      fake.aGoal(
        id: 1,
        title: 'Beta',
        area: 'Health',
        createdAt: DateTime(2026, 1, 3),
        updatedAt: DateTime(2026, 2, 1),
        targetDate: DateTime(2027, 5, 1),
      ),
      fake.aGoal(
        id: 2,
        title: 'alpha',
        area: 'Work',
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 2, 3),
      ),
      fake.aGoal(
        id: 3,
        title: 'Gamma',
        area: null,
        createdAt: DateTime(2026, 1, 2),
        updatedAt: DateTime(2026, 2, 2),
        targetDate: DateTime(2027, 1, 1),
      ),
    ];

    List<int> ids(GoalListQuery query) => [
      for (final goal in query.select(goals)) goal.id,
    ];

    test('areas keep goals in any chosen area, ignoring case', () {
      expect(ids(goalQuery(areas: {'health'})), [1]);
      expect(ids(goalQuery(areas: {'Health', 'WORK'})), [2, 1]);
    });

    test('a goal without an area never matches an area filter', () {
      expect(ids(goalQuery(areas: {'Work'})), [2]);
    });

    test('areasOf lists each area once, alphabetically, without blanks', () {
      final withBlank = [
        ...goals,
        fake.aGoal(id: 4, area: '  '),
        fake.aGoal(id: 5, area: 'health'),
      ];

      expect(GoalListQuery.areasOf(withBlank), ['Health', 'health', 'Work']);
    });

    test('the default order is recently updated', () {
      expect(ids(goalQuery()), [2, 3, 1]);
    });

    test('title ascending and descending ignore case', () {
      const title = ListSort(SortField.title, SortDirection.ascending);

      expect(ids(goalQuery(sort: title)), [2, 1, 3]);
      expect(
        ids(goalQuery(sort: title.withDirection(SortDirection.descending))),
        [3, 1, 2],
      );
    });

    test('created ascending and descending', () {
      const created = ListSort(SortField.created, SortDirection.ascending);

      expect(ids(goalQuery(sort: created)), [2, 3, 1]);
      expect(
        ids(goalQuery(sort: created.withDirection(SortDirection.descending))),
        [1, 3, 2],
      );
    });

    test('updated ascending is the reverse of the default', () {
      const updated = ListSort(SortField.updated, SortDirection.ascending);

      expect(ids(goalQuery(sort: updated)), [1, 3, 2]);
    });

    test('target date puts a goal without one last in both directions', () {
      const date = ListSort(SortField.date, SortDirection.ascending);

      expect(ids(goalQuery(sort: date)), [3, 1, 2]);
      expect(
        ids(goalQuery(sort: date.withDirection(SortDirection.descending))),
        [1, 3, 2],
      );
    });

    test(
      'equal values are ordered by newest update, whatever the direction',
      () {
        final same = [
          fake.aGoal(id: 1, title: 'Same', updatedAt: DateTime(2026, 3, 1)),
          fake.aGoal(id: 2, title: 'Same', updatedAt: DateTime(2026, 3, 2)),
        ];
        for (final direction in SortDirection.values) {
          final query = goalQuery(sort: ListSort(SortField.title, direction));

          expect([for (final goal in query.select(same)) goal.id], [2, 1]);
        }
      },
    );
  });
}
