import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/bloc/home_goals_cubit.dart';

import '../../support/goal_fakes.dart';

void main() {
  late FakeGoalCount count;
  late HomeGoalsCubit cubit;

  setUp(() {
    count = FakeGoalCount();
    cubit = HomeGoalsCubit(count);
  });
  tearDown(() => cubit.close());

  Future<void> emit(Result<int> result) async {
    count.watches.last.add(result);
    await pumpEventQueue();
  }

  test('starts untouched, then loads', () async {
    expect(cubit.state, isA<HomeGoalsInitialState>());

    cubit.load();

    expect(cubit.state, isA<HomeGoalsLoadingState>());
  });

  test('follows the count', () async {
    cubit.load();

    await emit(const Success(0));
    expect(cubit.state, isA<HomeGoalsEmptyState>());

    await emit(const Success(3));
    expect(cubit.state, const HomeGoalsLoadedState(3));
  });

  test('shows the new count after a change', () async {
    cubit.load();
    await emit(const Success(1));

    await emit(const Success(2));

    expect(cubit.state, const HomeGoalsLoadedState(2));
    expect(count.watches, hasLength(1));
  });

  test('reports a failure and retries by listening again', () async {
    cubit.load();
    await emit(const Failed(Failure(FailureKind.storageUnreadable)));
    expect(cubit.state, isA<HomeGoalsErrorState>());

    cubit.load();
    await emit(const Success(1));

    expect(cubit.state, const HomeGoalsLoadedState(1));
    expect(count.watches, hasLength(2));
    expect(count.watches.first.hasListener, isFalse);
  });

  test('stops listening when closed', () async {
    cubit.load();

    await cubit.close();

    expect(count.watches.single.hasListener, isFalse);
  });
}
