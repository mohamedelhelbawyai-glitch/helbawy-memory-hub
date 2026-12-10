import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/bloc/home_goals_in_progress_cubit.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_summary.dart';

import '../../support/goal_fakes.dart';

void main() {
  late FakeGoalsInProgress goals;
  late HomeGoalsInProgressCubit cubit;

  setUp(() {
    goals = FakeGoalsInProgress();
    cubit = HomeGoalsInProgressCubit(goals);
  });

  tearDown(() => cubit.close());

  Future<void> emit(Result<List<GoalSummary>> result) async {
    goals.watches.last.add(result);
    await pumpEventQueue();
  }

  GoalSummary aSummary({int id = 1, bool isFavorite = false}) => GoalSummary(
    id: id,
    title: 'Goal $id',
    area: null,
    targetDate: null,
    status: GoalStatus.inProgress,
    progress: 40,
    tags: const [],
    isFavorite: isFavorite,
  );

  test('starts untouched, then loads up to three goals', () async {
    expect(cubit.state, isA<HomeGoalsInProgressInitialState>());

    cubit.load();

    expect(cubit.state, isA<HomeGoalsInProgressLoadingState>());
    expect(goals.limits, equals([3]));
    expect(HomeGoalsInProgressCubit.shown, equals(3));
  });

  test('is empty without goals in progress', () async {
    cubit.load();
    await emit(const Success([]));
    expect(cubit.state, isA<HomeGoalsInProgressEmptyState>());
  });

  test('shows the goals it is given', () async {
    cubit.load();
    await emit(Success([aSummary(id: 1), aSummary(id: 2)]));
    expect(
      cubit.state,
      HomeGoalsInProgressLoadedState([aSummary(id: 1), aSummary(id: 2)]),
    );
  });

  test('follows a fresh list after a change, delete or restore', () async {
    cubit.load();
    await emit(Success([aSummary(id: 1), aSummary(id: 2)]));
    await emit(Success([aSummary(id: 3)]));
    expect(cubit.state, HomeGoalsInProgressLoadedState([aSummary(id: 3)]));
    await emit(const Success([]));
    expect(cubit.state, isA<HomeGoalsInProgressEmptyState>());
  });

  test('reports a failure and retries by listening again', () async {
    cubit.load();
    await emit(const Failed(Failure(FailureKind.storageUnreadable)));
    expect(cubit.state, isA<HomeGoalsInProgressErrorState>());

    cubit.load();
    await emit(Success([aSummary()]));

    expect(cubit.state, HomeGoalsInProgressLoadedState([aSummary()]));
    expect(goals.watches, hasLength(2));
    expect(goals.watches.first.hasListener, isFalse);
  });

  test('flips the star at once', () async {
    cubit.load();
    await emit(Success([aSummary()]));
    goals.holdFavorite = Completer<void>();
    final toggling = cubit.toggleFavorite(1);
    await pumpEventQueue();
    expect(
      cubit.state,
      HomeGoalsInProgressLoadedState([aSummary(isFavorite: true)]),
    );
    expect(goals.favorites, equals([(1, true)]));
    goals.holdFavorite!.complete();
    await toggling;
    expect(
      cubit.state,
      HomeGoalsInProgressLoadedState([aSummary(isFavorite: true)]),
    );
  });

  test('puts the star back and counts the failure', () async {
    cubit.load();
    await emit(Success([aSummary()]));
    goals.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);
    expect(
      cubit.state,
      HomeGoalsInProgressLoadedState([aSummary()], actionFailureCount: 1),
    );
  });

  test('ignores a second tap while saving', () async {
    cubit.load();
    await emit(Success([aSummary()]));
    goals.holdFavorite = Completer<void>();
    unawaited(cubit.toggleFavorite(1));
    unawaited(cubit.toggleFavorite(1));
    await pumpEventQueue();
    expect(goals.favorites, hasLength(1));
    goals.holdFavorite!.complete();
  });

  test('keeps the failure count across a fresh list', () async {
    cubit.load();
    await emit(Success([aSummary()]));
    goals.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);
    await emit(Success([aSummary(id: 2)]));
    expect(
      cubit.state,
      HomeGoalsInProgressLoadedState([aSummary(id: 2)], actionFailureCount: 1),
    );
  });

  test('stops listening when closed', () async {
    cubit.load();
    await cubit.close();
    expect(goals.watches.single.hasListener, isFalse);
  });
}
