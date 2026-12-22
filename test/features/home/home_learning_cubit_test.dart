import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/bloc/home_learning_cubit.dart';

import '../../support/learning_fakes.dart';

void main() {
  late FakeLearningCount count;
  late HomeLearningCubit cubit;

  setUp(() {
    count = FakeLearningCount();
    cubit = HomeLearningCubit(count);
  });
  tearDown(() => cubit.close());

  Future<void> emit(Result<int> result) async {
    count.watches.last.add(result);
    await pumpEventQueue();
  }

  test('starts untouched, then loads', () {
    expect(cubit.state, isA<HomeLearningInitialState>());

    cubit.load();

    expect(cubit.state, isA<HomeLearningLoadingState>());
  });

  test('follows the count', () async {
    cubit.load();

    await emit(const Success(0));
    expect(cubit.state, isA<HomeLearningEmptyState>());

    await emit(const Success(3));
    expect(cubit.state, const HomeLearningLoadedState(3));
  });

  test('shows the new count after a change', () async {
    cubit.load();
    await emit(const Success(1));

    await emit(const Success(2));

    expect(cubit.state, const HomeLearningLoadedState(2));
    expect(count.watches, hasLength(1));
  });

  test('reports a failure and retries by listening again', () async {
    cubit.load();
    await emit(const Failed(Failure(FailureKind.storageUnreadable)));
    expect(cubit.state, isA<HomeLearningErrorState>());

    cubit.load();
    await emit(const Success(1));

    expect(cubit.state, const HomeLearningLoadedState(1));
    expect(count.watches, hasLength(2));
    expect(count.watches.first.hasListener, isFalse);
  });

  test('stops listening when closed', () async {
    cubit.load();

    await cubit.close();

    expect(count.watches.single.hasListener, isFalse);
  });

  test('drops on delete and rises again on Undo', () async {
    cubit.load();
    await emit(const Success(2));

    await emit(const Success(1));
    expect(cubit.state, const HomeLearningLoadedState(1));

    await emit(const Success(2));
    expect(cubit.state, const HomeLearningLoadedState(2));
  });
}
