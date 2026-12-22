import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/domain/usecases/load_goals.dart';
import 'package:my_hub/features/goals/domain/usecases/set_goal_favorite.dart';
import 'package:my_hub/features/goals/domain/usecases/watch_goals.dart';
import 'package:my_hub/features/goals/presentation/bloc/goals_list_cubit.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';
import 'package:my_hub/shared/list_query/domain/usecases/load_list_sort.dart';
import 'package:my_hub/shared/list_query/domain/usecases/save_list_sort.dart';

import '../../../support/fake_list_sort_repository.dart';
import '../../../support/goal_fakes.dart';

void main() {
  late FakeGoalRepository goals;
  late FakeListSortRepository sorts;
  late GoalsListCubit cubit;

  const byTitle = ListSort(SortField.title, SortDirection.ascending);

  GoalsListCubit build() {
    final cubit = GoalsListCubit(
      loadGoals: LoadGoals(goals),
      watchGoals: WatchGoals(goals),
      setFavorite: SetGoalFavorite(goals),
      loadSort: LoadListSort(sorts),
      saveSort: SaveListSort(sorts),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  GoalsListLoadedState loaded() => cubit.state as GoalsListLoadedState;

  setUp(() {
    goals = FakeGoalRepository()
      ..items.addAll([
        aGoal(id: 1, title: 'Beta', updatedAt: DateTime(2026, 2, 1)),
        aGoal(id: 2, title: 'Alpha', updatedAt: DateTime(2026, 2, 2)),
      ]);
    sorts = FakeListSortRepository();
    cubit = build();
  });

  test('starts in the default order when nothing was saved', () async {
    await cubit.load();

    expect(loaded().query.sort, isNull);
    expect([for (final goal in loaded().shown) goal.id], [2, 1]);
  });

  test('applies the sort saved last time', () async {
    sorts.saved[ListId.goals] = byTitle;

    await cubit.load();

    expect(loaded().query.sort, byTitle);
    expect([for (final goal in loaded().shown) goal.title], ['Alpha', 'Beta']);
  });

  test('saves a newly chosen sort under the goals list', () async {
    await cubit.load();

    cubit.applyFilters(ListFilters(sort: byTitle));
    await pumpEventQueue();

    expect(sorts.saves.last, (ListId.goals, byTitle));
  });

  test('changing only a filter does not save again', () async {
    await cubit.load();
    cubit.applyFilters(ListFilters(sort: byTitle));
    await pumpEventQueue();
    final saves = sorts.saves.length;

    cubit.applyFilters(ListFilters(favoritesOnly: true, sort: byTitle));
    await pumpEventQueue();

    expect(sorts.saves, hasLength(saves));
  });

  test('clearing the filters forgets the saved sort', () async {
    sorts.saved[ListId.goals] = byTitle;
    await cubit.load();

    cubit.clearFilters();
    await pumpEventQueue();

    expect(loaded().query.sort, isNull);
    expect(sorts.saved, isEmpty);
  });

  test(
    'a new list opened later gets the saved sort, but no search or filters',
    () async {
      await cubit.load();
      cubit.search('alp');
      cubit.applyFilters(ListFilters(favoritesOnly: true, sort: byTitle));
      await pumpEventQueue();

      cubit = build();
      await cubit.load();

      expect(loaded().query.sort, byTitle);
      expect(loaded().query.search, '');
      expect(loaded().query.favoritesOnly, isFalse);
    },
  );

  test(
    'a sort chosen before the first read is not replaced by the saved one',
    () async {
      sorts.saved[ListId.goals] = byTitle;
      const chosen = ListSort(SortField.created, SortDirection.descending);
      cubit.applyFilters(const ListFilters(sort: chosen));

      await cubit.load();

      expect(loaded().query.sort, chosen);
    },
  );

  test('loading twice restores the saved sort only once', () async {
    sorts.saved[ListId.goals] = byTitle;
    await cubit.load();
    cubit.applyFilters(const ListFilters());

    await cubit.load();

    expect(loaded().query.sort, isNull);
  });
}
