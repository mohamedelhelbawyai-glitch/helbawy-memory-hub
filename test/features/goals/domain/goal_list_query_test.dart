import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/entities/goal.dart';
import 'package:my_hub/features/goals/domain/entities/goal_list_query.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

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
    expect(idsOf(const GoalListQuery().select(goals)), [1]);
    expect(
      idsOf(const GoalListQuery(status: GoalStatus.planned).select(goals)),
      [2],
    );
  });

  test('search matches title or tag, ignoring case and surrounding spaces', () {
    final goals = [
      aGoal(1, title: 'Read Books'),
      aGoal(2, title: 'Run', tags: ['Fitness']),
      aGoal(3, title: 'Cook'),
    ];
    expect(idsOf(const GoalListQuery(search: '  book ').select(goals)), [1]);
    expect(idsOf(const GoalListQuery(search: 'FIT').select(goals)), [2]);
  });

  test('favorites only', () {
    final goals = [aGoal(1), aGoal(2, isFavorite: true)];
    expect(idsOf(const GoalListQuery(favoritesOnly: true).select(goals)), [2]);
  });

  test('tags match any of the chosen ones', () {
    final goals = [
      aGoal(1, tags: ['a']),
      aGoal(2, tags: ['b']),
      aGoal(3, tags: ['c']),
    ];
    expect(idsOf(const GoalListQuery(tags: {'a', 'b'}).select(goals)), [2, 1]);
  });

  test('recently updated first, ties by created then id', () {
    final goals = [
      aGoal(1, updated: 2),
      aGoal(2, updated: 3),
      aGoal(3, updated: 2, created: 5),
      aGoal(4, updated: 2, created: 5),
    ];
    expect(idsOf(const GoalListQuery().select(goals)), [2, 4, 3, 1]);
  });

  test('title A to Z ignores case, ties by updated then id', () {
    final goals = [
      aGoal(1, title: 'beta'),
      aGoal(2, title: 'Alpha', updated: 1),
      aGoal(3, title: 'alpha', updated: 2),
    ];
    expect(idsOf(const GoalListQuery(sort: GoalSort.titleAToZ).select(goals)), [
      3,
      2,
      1,
    ]);
  });

  test('target date earliest first, no date last, ties by updated', () {
    final goals = [
      aGoal(1),
      aGoal(2, targetDate: DateTime(2027, 3, 1)),
      aGoal(3, targetDate: DateTime(2027, 1, 1), updated: 1),
      aGoal(4, targetDate: DateTime(2027, 1, 1), updated: 2),
    ];
    expect(
      idsOf(const GoalListQuery(sort: GoalSort.targetDate).select(goals)),
      [4, 3, 2, 1],
    );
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
    expect(const GoalListQuery().activeFilterCount, 0);
    expect(
      const GoalListQuery(
        favoritesOnly: true,
        tags: {'a', 'b'},
        sort: GoalSort.titleAToZ,
      ).activeFilterCount,
      4,
    );
  });

  test('withoutFilters keeps status and search', () {
    const query = GoalListQuery(
      status: GoalStatus.done,
      search: 'run',
      favoritesOnly: true,
      tags: {'a'},
      sort: GoalSort.targetDate,
    );
    expect(
      query.withoutFilters(),
      const GoalListQuery(status: GoalStatus.done, search: 'run'),
    );
  });

  test('cleared also empties the search', () {
    const query = GoalListQuery(
      status: GoalStatus.done,
      search: 'run',
      favoritesOnly: true,
      tags: {'a'},
      sort: GoalSort.targetDate,
    );
    expect(query.cleared(), const GoalListQuery(status: GoalStatus.done));
  });
}
