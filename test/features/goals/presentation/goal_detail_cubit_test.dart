import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/features/goals/domain/usecases/get_goal.dart';
import 'package:my_hub/features/goals/domain/usecases/mark_goal_done.dart';
import 'package:my_hub/features/goals/domain/usecases/set_goal_favorite.dart';
import 'package:my_hub/features/goals/domain/usecases/set_goal_milestone_done.dart';
import 'package:my_hub/features/goals/domain/usecases/set_goal_progress.dart';
import 'package:my_hub/features/goals/domain/usecases/watch_goals.dart';
import 'package:my_hub/features/goals/presentation/bloc/goal_detail_cubit.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

import '../../../support/goal_fakes.dart';

void main() {
  late FakeGoalRepository goals;

  setUp(() {
    goals = FakeGoalRepository()
      ..items.add(aGoal(id: 1, status: GoalStatus.planned, progress: 0));
  });

  const milestones = [
    GoalMilestone(id: 11, title: 'One', isDone: false),
    GoalMilestone(id: 12, title: 'Two', isDone: false),
  ];

  GoalDetailCubit build([int id = 1]) {
    final cubit = GoalDetailCubit(
      id,
      getGoal: GetGoal(goals),
      watchGoals: WatchGoals(goals),
      setFavorite: SetGoalFavorite(goals),
      setProgress: SetGoalProgress(goals),
      setMilestoneDone: SetGoalMilestoneDone(goals),
      markDone: MarkGoalDone(goals),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  GoalDetailLoadedState loaded(GoalDetailCubit cubit) =>
      cubit.state as GoalDetailLoadedState;

  test('goes from initial through loading to loaded', () async {
    final cubit = build();
    expect(cubit.state, isA<GoalDetailInitialState>());
    final states = <GoalDetailState>[];
    cubit.stream.listen(states.add);

    await cubit.load();
    await pumpEventQueue();

    expect(states, [
      isA<GoalDetailLoadingState>(),
      isA<GoalDetailLoadedState>(),
    ]);
  });

  test('an unknown goal is gone', () async {
    final cubit = build(99);

    await cubit.load();

    expect(cubit.state, isA<GoalDetailNotFoundState>());
  });

  test('a read failure can be retried', () async {
    goals.isUnreadable = true;
    final cubit = build();
    await cubit.load();
    expect(cubit.state, isA<GoalDetailErrorState>());

    goals.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<GoalDetailLoadedState>());
  });

  test('goes to NotFound when the goal disappears', () async {
    final cubit = build();
    await cubit.load();

    goals.items.clear();
    goals.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, isA<GoalDetailNotFoundState>());
  });

  test('setProgress moves a Planned goal to In progress at once', () async {
    final cubit = build();
    await cubit.load();
    final saving = cubit.setProgress(42);
    expect(loaded(cubit).goal.progress, 40);
    expect(loaded(cubit).goal.status, GoalStatus.inProgress);
    await saving;
    await pumpEventQueue();
    expect(goals.items.single.progress, 40);
  });

  test('setProgress puts the saved value back when saving fails', () async {
    final cubit = build();
    await cubit.load();
    goals.trackingFailure = FailureKind.saveFailed;
    await cubit.setProgress(60);
    expect(loaded(cubit).goal.progress, 0);
    expect(loaded(cubit).goal.status, GoalStatus.planned);
    expect(loaded(cubit).failedAction, GoalDetailAction.tracking);
    expect(loaded(cubit).actionFailureCount, 1);
  });

  test('a failed progress save keeps a star set meanwhile', () async {
    final cubit = build();
    await cubit.load();
    final hold = goals.holdTracking = Completer<void>();
    goals.trackingFailure = FailureKind.saveFailed;
    final saving = cubit.setProgress(60);
    await cubit.toggleFavorite();
    hold.complete();
    await saving;

    expect(loaded(cubit).goal.progress, 0);
    expect(loaded(cubit).goal.isFavorite, isTrue);
  });

  test('setProgress is ignored with milestones or when not open', () async {
    goals.items
      ..clear()
      ..add(aGoal(id: 1, milestones: milestones, progress: 0));
    goals.items.add(aGoal(id: 2, status: GoalStatus.done, progress: 100));
    final withMilestones = build();
    await withMilestones.load();
    await withMilestones.setProgress(50);
    final done = build(2);
    await done.load();
    await done.setProgress(50);
    expect(goals.tracked, isEmpty);
  });

  test('setMilestoneDone recomputes progress and saves', () async {
    goals.items
      ..clear()
      ..add(
        aGoal(
          id: 1,
          status: GoalStatus.planned,
          progress: 0,
          milestones: milestones,
        ),
      );
    final cubit = build();
    await cubit.load();
    await cubit.setMilestoneDone(11, isDone: true);
    await pumpEventQueue();
    expect(loaded(cubit).goal.progress, 50);
    expect(loaded(cubit).goal.status, GoalStatus.inProgress);
    expect(goals.items.single.milestones.first.isDone, isTrue);
  });

  test('setMilestoneDone reverts when saving fails', () async {
    goals.items
      ..clear()
      ..add(
        aGoal(
          id: 1,
          status: GoalStatus.planned,
          progress: 0,
          milestones: milestones,
        ),
      );
    final cubit = build();
    await cubit.load();
    goals.trackingFailure = FailureKind.saveFailed;
    await cubit.setMilestoneDone(11, isDone: true);
    expect(loaded(cubit).goal.progress, 0);
    expect(loaded(cubit).goal.milestones.first.isDone, isFalse);
    expect(loaded(cubit).failedAction, GoalDetailAction.tracking);
  });

  test('reaching 100% asks once to mark it done', () async {
    final cubit = build();
    await cubit.load();
    await cubit.setProgress(100);
    await pumpEventQueue();
    expect(loaded(cubit).doneQuestionCount, 1);
    expect(loaded(cubit).goal.status, GoalStatus.inProgress);
  });

  test('markDone succeeds through the change stream', () async {
    final cubit = build();
    await cubit.load();
    await cubit.markDone();
    await pumpEventQueue();
    expect(loaded(cubit).goal.status, GoalStatus.done);
    expect(goals.markedDone, [1]);
  });

  test('markDone failure is reported', () async {
    final cubit = build();
    await cubit.load();
    goals.markDoneFailure = FailureKind.saveFailed;
    await cubit.markDone();
    expect(loaded(cubit).failedAction, GoalDetailAction.markDone);
    expect(loaded(cubit).actionFailureCount, 1);
  });

  test('markDone ignores a repeat tap while saving', () async {
    final cubit = build();
    await cubit.load();
    final hold = goals.holdMarkDone = Completer<void>();
    final first = cubit.markDone();
    final second = cubit.markDone();
    hold.complete();
    await Future.wait([first, second]);
    expect(goals.markedDone, [1]);
  });

  test('a reload keeps the failure and question counts', () async {
    final cubit = build();
    await cubit.load();
    goals.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite();
    goals.favoriteFailure = null;
    await cubit.setProgress(100);
    goals.notifyChanged();
    await pumpEventQueue();
    expect(loaded(cubit).actionFailureCount, 1);
    expect(loaded(cubit).doneQuestionCount, 1);
    expect(loaded(cubit).failedAction, GoalDetailAction.favorite);
  });

  test('toggleFavorite stars at once and reverts on failure', () async {
    final cubit = build();
    await cubit.load();
    await cubit.toggleFavorite();
    await pumpEventQueue();
    expect(loaded(cubit).goal.isFavorite, isTrue);
    goals.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite();
    expect(loaded(cubit).goal.isFavorite, isTrue);
    expect(loaded(cubit).failedAction, GoalDetailAction.favorite);
  });

  test('stops listening when closed', () async {
    final cubit = build();
    await cubit.load();
    await cubit.close();
    expect(goals.listeners, 0);
  });
}
