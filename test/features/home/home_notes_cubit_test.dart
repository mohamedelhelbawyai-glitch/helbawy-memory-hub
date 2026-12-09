import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/bloc/home_notes_cubit.dart';

import '../../support/note_fakes.dart';

void main() {
  late FakeNoteCount count;
  late HomeNotesCubit cubit;

  setUp(() {
    count = FakeNoteCount();
    cubit = HomeNotesCubit(count);
  });
  tearDown(() => cubit.close());

  Future<void> emit(Result<int> result) async {
    count.watches.last.add(result);
    await pumpEventQueue();
  }

  test('starts untouched, then loads', () async {
    expect(cubit.state, isA<HomeNotesInitialState>());

    cubit.load();

    expect(cubit.state, isA<HomeNotesLoadingState>());
  });

  test('follows the count', () async {
    cubit.load();

    await emit(const Success(0));
    expect(cubit.state, isA<HomeNotesEmptyState>());

    await emit(const Success(3));
    expect(cubit.state, const HomeNotesLoadedState(3));
  });

  test('reports a failure and retries by listening again', () async {
    cubit.load();
    await emit(const Failed(Failure(FailureKind.storageUnreadable)));
    expect(cubit.state, isA<HomeNotesErrorState>());

    cubit.load();
    await emit(const Success(1));

    expect(cubit.state, const HomeNotesLoadedState(1));
    expect(count.watches, hasLength(2));
    expect(count.watches.first.hasListener, isFalse);
  });

  test('stops listening when closed', () async {
    cubit.load();

    await cubit.close();

    expect(count.watches.single.hasListener, isFalse);
  });
}
