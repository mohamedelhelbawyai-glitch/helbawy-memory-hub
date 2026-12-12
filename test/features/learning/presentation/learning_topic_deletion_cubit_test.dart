import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/domain/usecases/delete_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/restore_learning_topic.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_deletion_cubit.dart';
import 'package:my_hub/utils/style/app_motion.dart';

import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';

void main() {
  const window = DeleteLearningTopic.undoWindow;

  late FakeLearningTopicRepository topics;
  late TestClock clock;

  LearningTopicDeletionCubit build() => LearningTopicDeletionCubit(
    deleteTopic: DeleteLearningTopic(topics),
    restoreTopic: RestoreLearningTopic(topics),
    clock: clock.call,
  );

  setUp(() {
    topics = FakeLearningTopicRepository()
      ..items.addAll([aLearningTopic(), aLearningTopic(id: 2)]);
    clock = TestClock();
  });

  /// Runs with fake timers, which `testWidgets` provides.
  void scenario(
    String name,
    Future<void> Function(WidgetTester tester, LearningTopicDeletionCubit cubit)
    body,
  ) => testWidgets(name, (tester) async {
    final cubit = build();
    await body(tester, cubit);
    await cubit.close();
  });

  LearningTopicDeletionPendingState pending(LearningTopicDeletionCubit cubit) =>
      cubit.state as LearningTopicDeletionPendingState;

  Future<void> pass(WidgetTester tester, Duration duration) async {
    clock.advance(duration);
    await tester.pump(duration);
  }

  test('the line lasts as long as the offer', () {
    expect(AppMotion.undo, window);
  });

  scenario('offers Undo for five seconds', (tester, cubit) async {
    expect(cubit.state, isA<LearningTopicDeletionIdleState>());

    expect(await cubit.delete(1), isTrue);

    expect(pending(cubit).topicId, 1);
    expect(pending(cubit).deadline, clock.now.add(window));
    await pass(tester, window - const Duration(milliseconds: 1));
    expect(cubit.state, isA<LearningTopicDeletionPendingState>());
    await pass(tester, const Duration(milliseconds: 1));
    expect(cubit.state, isA<LearningTopicDeletionIdleState>());
  });

  scenario('Undo in time restores the topic', (tester, cubit) async {
    await cubit.delete(1);
    await cubit.undo();
    expect(
      cubit.state,
      isA<LearningTopicDeletionRestoredState>().having(
        (state) => state.topicId,
        'topicId',
        1,
      ),
    );
    expect(topics.deleted, isEmpty);
    expect(topics.items, hasLength(2));
  });

  scenario('Undo after the deadline withdraws the offer', (
    tester,
    cubit,
  ) async {
    await cubit.delete(1);
    clock.advance(window);
    await cubit.undo();
    expect(cubit.state, isA<LearningTopicDeletionIdleState>());
    expect(topics.deleted.keys, [1]);
  });

  scenario('a failed delete is counted and keeps the earlier offer', (
    tester,
    cubit,
  ) async {
    await cubit.delete(1);
    topics.deleteFailure = FailureKind.saveFailed;
    expect(await cubit.delete(2), isFalse);
    expect(pending(cubit).topicId, 1);
    expect(cubit.state.deleteFailureCount, 1);
  });

  scenario('a failed Undo is offered again for five seconds', (
    tester,
    cubit,
  ) async {
    await cubit.delete(1);
    await pass(tester, const Duration(seconds: 3));
    topics.restoreFailure = FailureKind.saveFailed;
    await cubit.undo();
    expect(pending(cubit).undoFailureCount, 1);
    expect(pending(cubit).deadline, clock.now.add(window));
    await pass(tester, window);
    expect(cubit.state, isA<LearningTopicDeletionIdleState>());
  });

  scenario('a second delete while one runs is ignored', (tester, cubit) async {
    final hold = topics.holdDelete = Completer<void>();
    final first = cubit.delete(1);
    expect(await cubit.delete(2), isFalse);
    hold.complete();
    expect(await first, isTrue);
    expect(pending(cubit).topicId, 1);
    expect(topics.deleted.keys, [1]);
  });

  scenario('a second Undo while one runs is ignored', (tester, cubit) async {
    await cubit.delete(1);
    final first = cubit.undo();
    await cubit.undo();
    await first;
    expect(cubit.state, isA<LearningTopicDeletionRestoredState>());
    expect(topics.items, hasLength(2));
  });

  scenario('a newer delete replaces the offer with a new offerId', (
    tester,
    cubit,
  ) async {
    await cubit.delete(1);
    final earlier = pending(cubit).offerId;
    await cubit.delete(2);
    expect(pending(cubit).topicId, 2);
    expect(pending(cubit).offerId, greaterThan(earlier));
  });

  scenario('clear withdraws the offer', (tester, cubit) async {
    await cubit.delete(1);
    cubit.clear();
    expect(cubit.state, isA<LearningTopicDeletionIdleState>());
    await cubit.undo();
    expect(topics.deleted.keys, [1]);
  });

  scenario('a delete finishing after clear does not bring the offer back', (
    tester,
    cubit,
  ) async {
    final hold = topics.holdDelete = Completer<void>();
    final deleting = cubit.delete(1);
    cubit.clear();
    hold.complete();
    await deleting;
    expect(cubit.state, isA<LearningTopicDeletionIdleState>());
  });

  testWidgets('closing cancels the timer', (tester) async {
    final cubit = build();
    await cubit.delete(1);
    await cubit.close();
    await tester.pump(window);
    expect(tester.takeException(), isNull);
  });
}
