import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/domain/entities/learning_list_query.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/entities/learning_title_order.dart';
import 'package:my_hub/features/learning/domain/usecases/load_learning_topics.dart';
import 'package:my_hub/features/learning/domain/usecases/set_learning_topic_favorite.dart';
import 'package:my_hub/features/learning/domain/usecases/watch_learning_topics.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_list_cubit.dart';

import '../../../support/learning_fakes.dart';

void main() {
  late FakeLearningTopicRepository topics;
  late LearningListCubit cubit;

  setUp(() {
    topics = FakeLearningTopicRepository();
    cubit = LearningListCubit(
      loadTopics: LoadLearningTopics(topics),
      watchTopics: WatchLearningTopics(topics),
      setFavorite: SetLearningTopicFavorite(topics),
    );
  });

  tearDown(() => cubit.close());

  test('starts Initial, then Loading, then Loaded', () async {
    expect(cubit.state, isA<LearningListInitialState>());
    topics.holdReads = Completer<void>();

    final loading = cubit.load();
    expect(cubit.state, isA<LearningListLoadingState>());

    topics.items.add(aLearningTopic(id: 1));
    topics.holdReads!.complete();
    await loading;

    final loaded = cubit.state as LearningListLoadedState;
    expect(loaded.topics.map((t) => t.id), [1]);
    expect(loaded.query, const LearningListQuery());
  });

  test('read failure emits Error (never empty) and load() retries', () async {
    topics.isUnreadable = true;
    await cubit.load();

    expect(cubit.state, isA<LearningListErrorState>());

    topics.isUnreadable = false;
    topics.items.add(aLearningTopic(id: 2));
    await cubit.load();

    final loaded = cubit.state as LearningListLoadedState;
    expect(loaded.topics.map((t) => t.id), [2]);
  });

  test('selectStage switches tab preserving filters/sort and applies if called before initial load', () async {
    topics.items.addAll([
      aLearningTopic(id: 1, stage: LearningStage.toLearn),
      aLearningTopic(id: 2, stage: LearningStage.learned),
    ]);

    cubit.selectStage(LearningStage.learned);
    await cubit.load();

    var loaded = cubit.state as LearningListLoadedState;
    expect(loaded.query.stage, LearningStage.learned);
    expect(loaded.shownIn(LearningTitleOrder.latinFirst).map((t) => t.id), [2]);

    cubit.applyQuery(
      const LearningListQuery(
        priorities: {LearningPriority.high},
        favoritesOnly: true,
        tags: {'dart'},
        sort: LearningSort.reviewDate,
      ),
    );
    cubit.selectStage(LearningStage.toLearn);

    loaded = cubit.state as LearningListLoadedState;
    expect(loaded.query.stage, LearningStage.toLearn);
    expect(loaded.query.priorities, {LearningPriority.high});
    expect(loaded.query.favoritesOnly, isTrue);
    expect(loaded.query.tags, {'dart'});
    expect(loaded.query.sort, LearningSort.reviewDate);
  });

  test('query update methods preserve the selected stage', () async {
    await cubit.load();
    cubit.selectStage(LearningStage.learning);
    cubit.applyQuery(
      const LearningListQuery(
        stage: LearningStage.toLearn,
        priorities: {LearningPriority.high, LearningPriority.low},
        favoritesOnly: true,
        tags: {'dart', 'sql'},
        sort: LearningSort.titleAToZ,
      ),
    );

    var query = (cubit.state as LearningListLoadedState).query;
    expect(query.stage, LearningStage.learning);
    expect(query.priorities, {LearningPriority.high, LearningPriority.low});

    cubit.removePriority(LearningPriority.high);
    expect((cubit.state as LearningListLoadedState).query.priorities, {
      LearningPriority.low,
    });

    cubit.removeTag('dart');
    expect((cubit.state as LearningListLoadedState).query.tags, {'sql'});

    cubit.removeFavoritesOnly();
    expect(
      (cubit.state as LearningListLoadedState).query.favoritesOnly,
      isFalse,
    );

    cubit.resetSort();
    expect(
      (cubit.state as LearningListLoadedState).query.sort,
      LearningSort.priorityThenReviewDate,
    );

    cubit.clearAll();
    query = (cubit.state as LearningListLoadedState).query;
    expect(query, const LearningListQuery(stage: LearningStage.learning));
  });

  test('background reload preserves query and actionFailureCount, and drops stale reads', () async {
    topics.items.add(aLearningTopic(id: 1, title: 'First'));
    await cubit.load();
    cubit.selectStage(LearningStage.learning);
    topics.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);
    expect((cubit.state as LearningListLoadedState).actionFailureCount, 1);

    final slowRead = Completer<void>();
    topics.holdReads = slowRead;
    topics.notifyChanged();
    await pumpEventQueue();

    // Trigger a newer read that finishes first.
    topics.holdReads = null;
    topics.items.add(aLearningTopic(id: 2, title: 'Second'));
    topics.notifyChanged();
    await pumpEventQueue();

    slowRead.complete();
    await pumpEventQueue();

    final loaded = cubit.state as LearningListLoadedState;
    expect(loaded.topics.map((t) => t.id), unorderedEquals([1, 2]));
    expect(loaded.query.stage, LearningStage.learning);
    expect(loaded.actionFailureCount, 1);
  });

  test('toggleFavorite is optimistic, guards repeat taps per id, keeps order, and reverts on failure', () async {
    topics.items.addAll([
      aLearningTopic(id: 1, title: 'A', updatedAt: DateTime(2026, 2, 2)),
      aLearningTopic(id: 2, title: 'B', updatedAt: DateTime(2026, 2, 1)),
    ]);
    await cubit.load();

    topics.holdFavorite = Completer<void>();
    final first = cubit.toggleFavorite(1);
    expect(
      (cubit.state as LearningListLoadedState).topics.first.isFavorite,
      isTrue,
    );
    // Repeated tap on same id while in-flight is ignored.
    await cubit.toggleFavorite(1);
    topics.holdFavorite!.complete();
    await first;

    var loaded = cubit.state as LearningListLoadedState;
    expect(loaded.topics.map((t) => t.id), [1, 2]);
    expect(loaded.topics.first.isFavorite, isTrue);

    // Failure reverts star and increments actionFailureCount.
    topics.holdFavorite = null;
    topics.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);

    loaded = cubit.state as LearningListLoadedState;
    expect(loaded.topics.first.isFavorite, isTrue);
    expect(loaded.actionFailureCount, 1);
  });

  test('cancels change subscription on close', () async {
    await cubit.load();
    expect(topics.listeners, 1);

    await cubit.close();
    expect(topics.listeners, 0);
  });
}
