import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/usecases/load_goals.dart';
import 'package:my_hub/features/goals/domain/usecases/set_goal_favorite.dart';
import 'package:my_hub/features/goals/domain/usecases/watch_goals.dart';
import 'package:my_hub/features/goals/presentation/bloc/goals_list_cubit.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

import '../../../support/goal_fakes.dart';

void main() {
  late FakeGoalRepository goals;
  late GoalsListCubit cubit;
  late List<GoalsListState> states;

  setUp(() {
    goals = FakeGoalRepository();
    cubit = GoalsListCubit(
      loadGoals: LoadGoals(goals),
      watchGoals: WatchGoals(goals),
      setFavorite: SetGoalFavorite(goals),
    );
    states = [];
    cubit.stream.listen(states.add);
  });

  tearDown(() => cubit.close());

  GoalsListLoadedState loaded() => cubit.state as GoalsListLoadedState;

  test('goes from initial through loading to loaded', () async {
    expect(cubit.state, isA<GoalsListInitialState>());

    await cubit.load();
    await pumpEventQueue();

    expect(states, [isA<GoalsListLoadingState>(), isA<GoalsListLoadedState>()]);
    expect(loaded().isEmpty, isTrue);
  });

  test('shows a read failure, never emptiness, and retries', () async {
    goals.isUnreadable = true;
    await cubit.load();
    expect(cubit.state, isA<GoalsListErrorState>());

    goals.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<GoalsListLoadedState>());
    expect(goals.listeners, 1);
  });

  test('starts on In progress and counts every status', () async {
    goals.items.addAll([
      aGoal(id: 1),
      aGoal(id: 2, status: GoalStatus.planned),
      aGoal(id: 3, status: GoalStatus.planned),
    ]);
    await cubit.load();

    expect(loaded().query.status, GoalStatus.inProgress);
    expect(loaded().shown.map((goal) => goal.id), [1]);
    expect(loaded().counts, {
      GoalStatus.inProgress: 1,
      GoalStatus.planned: 2,
      GoalStatus.done: 0,
      GoalStatus.abandoned: 0,
    });
  });

  test('selectStatus shows that tab', () async {
    goals.items.addAll([
      aGoal(id: 1),
      aGoal(id: 2, status: GoalStatus.planned),
    ]);
    await cubit.load();
    cubit.selectStatus(GoalStatus.planned);

    expect(loaded().shown.map((goal) => goal.id), [2]);
    expect(loaded().isTabEmpty, isFalse);
  });

  test('selectStatus before the first read still applies', () async {
    goals.items.add(aGoal(id: 2, status: GoalStatus.done));
    cubit.selectStatus(GoalStatus.done);
    await cubit.load();

    expect(loaded().query.status, GoalStatus.done);
    expect(loaded().shown.single.id, 2);
  });

  test('a background reload keeps the tab and the failure count', () async {
    goals.items.add(aGoal(id: 1));
    await cubit.load();
    goals.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);
    cubit.selectStatus(GoalStatus.planned);
    goals.items.add(aGoal(id: 2, status: GoalStatus.planned));
    goals.notifyChanged();
    await pumpEventQueue();

    expect(loaded().query.status, GoalStatus.planned);
    expect(loaded().actionFailureCount, 1);
    expect(loaded().shown.single.id, 2);
  });

  test('only the latest read is shown', () async {
    goals.items.add(aGoal(id: 1));
    final hold = goals.holdReads = Completer<void>();
    final loading = cubit.load();
    goals.items.add(aGoal(id: 2));
    goals.notifyChanged();
    await pumpEventQueue();
    hold.complete();
    await loading;
    await pumpEventQueue();

    expect(states.whereType<GoalsListLoadedState>(), hasLength(1));
    expect(loaded().goals, hasLength(2));
  });

  test('toggleFavorite stars at once without reordering', () async {
    goals.items.addAll([
      aGoal(id: 1, updatedAt: DateTime(2026, 12, 1)),
      aGoal(id: 2, updatedAt: DateTime(2026, 12, 5)),
    ]);
    await cubit.load();
    await cubit.toggleFavorite(1);

    expect(loaded().shown.map((goal) => goal.id), [2, 1]);
    expect(loaded().shown.last.isFavorite, isTrue);
    expect(goals.items.firstWhere((goal) => goal.id == 1).isFavorite, isTrue);
  });

  test('toggleFavorite reverts and counts a failure', () async {
    goals.items.add(aGoal(id: 1));
    await cubit.load();
    goals.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);

    expect(loaded().goals.single.isFavorite, isFalse);
    expect(loaded().actionFailureCount, 1);
  });

  test('toggleFavorite ignores a second tap while saving', () async {
    goals.items.add(aGoal(id: 1));
    await cubit.load();
    final hold = goals.holdFavorite = Completer<void>();

    final first = cubit.toggleFavorite(1);
    final second = cubit.toggleFavorite(1);
    await pumpEventQueue();
    expect(loaded().goals.single.isFavorite, isTrue);

    hold.complete();
    await Future.wait([first, second]);

    expect(loaded().goals.single.isFavorite, isTrue);
    expect(goals.items.single.isFavorite, isTrue);
  });

  test('stops listening when closed', () async {
    await cubit.load();
    await cubit.close();

    expect(goals.listeners, 0);
  });
}
