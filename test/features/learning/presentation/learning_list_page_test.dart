import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_learning_row.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/usecases/load_learning_topics.dart';
import 'package:my_hub/features/learning/domain/usecases/set_learning_topic_favorite.dart';
import 'package:my_hub/features/learning/domain/usecases/watch_learning_topics.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_list_cubit.dart';
import 'package:my_hub/features/learning/presentation/widgets/add_topic_button.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_tab_request_listener.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_topic_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/app_badge.dart';
import 'package:my_hub/shared/widgets/shimmer_container.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';

void main() {
  Future<AppHarness> openList(
    WidgetTester tester, {
    void Function(AppHarness app)? seed,
    String language = 'en',
  }) async {
    tester.platformDispatcher.localesTestValue = [Locale(language)];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    seedFinishedOwner();
    final app = AppHarness(tester);
    seed?.call(app);
    await app.launch();
    await app.tap(find.byType(HomeLearningRow));
    return app;
  }

  testWidgets(
    'shows three stage tabs with counts, To learn selected by default, and default sort',
    (tester) async {
      final app = await openList(
        tester,
        seed: (app) {
          app.learningTopics.items.addAll([
            aLearningTopic(
              id: 1,
              title: 'Low dated',
              priority: LearningPriority.low,
              reviewOn: DateTime(2026, 3, 1),
            ),
            aLearningTopic(
              id: 2,
              title: 'High undated',
              priority: LearningPriority.high,
              reviewOn: null,
            ),
            aLearningTopic(
              id: 3,
              title: 'High later',
              priority: LearningPriority.high,
              reviewOn: DateTime(2026, 4, 1),
              updatedAt: DateTime(2026, 2, 1),
            ),
            aLearningTopic(
              id: 4,
              title: 'High earlier',
              priority: LearningPriority.high,
              reviewOn: DateTime(2026, 3, 10),
            ),
            aLearningTopic(
              id: 5,
              title: 'Medium dated',
              priority: LearningPriority.medium,
              reviewOn: DateTime(2026, 3, 5),
            ),
            aLearningTopic(
              id: 6,
              title: 'Active study',
              stage: LearningStage.learning,
            ),
            aLearningTopic(
              id: 7,
              title: 'Done study',
              stage: LearningStage.learned,
            ),
          ]);
        },
      );

      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.controller!.index, 0);
      expect(find.text('To learn'), findsWidgets);
      expect(find.text('Learning'), findsOneWidget);
      expect(find.text('Learned'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2));
      expect(find.byType(AddTopicButton), findsOneWidget);

      final order = [
        'High earlier',
        'High later',
        'High undated',
        'Medium dated',
        'Low dated',
      ];
      for (var i = 0; i < order.length - 1; i++) {
        expect(
          tester.getTopLeft(find.text(order[i])).dy,
          lessThan(tester.getTopLeft(find.text(order[i + 1])).dy),
        );
      }
      expect(find.text('Active study'), findsNothing);
      expect(find.text('Done study'), findsNothing);

      await app.close();
    },
  );

  testWidgets(
    'row displays ellipsis title, link counts, review date or No review date, priority badge variants, 2 tags +N, star, and never repeats Source',
    (tester) async {
      final app = await openList(
        tester,
        seed: (app) {
          app.learningTopics.items.addAll([
            aLearningTopic(
              id: 1,
              title: 'High topic',
              source: 'Hidden source text',
              priority: LearningPriority.high,
              resourceLinks: const [],
              reviewOn: DateTime(2026, 5, 14),
              tags: const ['dart', 'async', 'isolates', 'perf'],
            ),
            aLearningTopic(
              id: 2,
              title: 'Medium topic',
              priority: LearningPriority.medium,
              resourceLinks: const ['https://dart.dev'],
              reviewOn: null,
            ),
            aLearningTopic(
              id: 3,
              title: 'Low topic',
              priority: LearningPriority.low,
              resourceLinks: const [
                'https://a.example.com',
                'https://b.example.com',
                'https://c.example.com',
              ],
              reviewOn: null,
            ),
          ]);
        },
      );

      final titleWidget = tester.widget<Text>(find.text('High topic'));
      expect(titleWidget.maxLines, 1);
      expect(titleWidget.overflow, TextOverflow.ellipsis);

      expect(find.text('0 links · 14 May 2026'), findsOneWidget);
      expect(find.text('1 link · No review date'), findsOneWidget);
      expect(find.text('3 links · No review date'), findsOneWidget);
      expect(find.text('Hidden source text'), findsNothing);

      final badges = tester
          .widgetList<AppBadge>(find.byType(AppBadge))
          .toList();
      expect(badges[0].variant, AppBadgeVariant.warning);
      expect(badges[1].variant, AppBadgeVariant.outline);
      expect(badges[2].variant, AppBadgeVariant.neutral);

      expect(find.text('dart'), findsOneWidget);
      expect(find.text('async'), findsOneWidget);
      expect(find.text('+2'), findsOneWidget);
      expect(find.text('isolates'), findsNothing);

      await app.close();
    },
  );

  testWidgets('Arabic CLDR link-count plurals render with Western digits', (
    tester,
  ) async {
    final ar = lookupAppLocalizations(const Locale('ar'));
    const cases = [
      (0, '0 روابط'),
      (1, 'رابط واحد'),
      (2, 'رابطان'),
      (3, '3 روابط'),
      (10, '10 روابط'),
      (11, '11 رابطًا'),
      (99, '99 رابطًا'),
      (100, '100 رابط'),
      (103, '103 روابط'),
      (111, '111 رابطًا'),
    ];
    for (final (n, expected) in cases) {
      expect(ar.learningLinkCount(n), expected, reason: 'n=$n');
    }

    final app = await openList(
      tester,
      language: 'ar',
      seed: (app) {
        app.learningTopics.items.add(
          aLearningTopic(
            id: 1,
            title: 'تزامن دارت',
            resourceLinks: const [
              'https://a.example.com',
              'https://b.example.com',
            ],
            reviewOn: null,
          ),
        );
      },
    );

    expect(find.text('رابطان · بلا موعد مراجعة'), findsOneWidget);
    await app.close();
  });

  testWidgets(
    'star toggles without opening detail and reverts with snackbar on failure',
    (tester) async {
      final app = await openList(
        tester,
        seed: (app) {
          app.learningTopics.items.add(aLearningTopic(id: 1, title: 'Dart'));
        },
      );

      await app.tap(find.byTooltip('Add to favorites'));
      expect(app.learningTopics.items.single.isFavorite, isTrue);
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);
      // Still on list page (not detail).
      expect(find.byType(LearningTopicRow), findsOneWidget);

      app.learningTopics.favoriteFailure = FailureKind.saveFailed;
      await app.tap(find.byTooltip('Remove from favorites'));
      expect(find.text('Could not save. Try again.'), findsOneWidget);
      expect(find.byTooltip('Remove from favorites'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'empty list shows command empty state with Add topic and no filter button',
    (tester) async {
      final app = await openList(tester);

      expect(find.text(r'$ ls learning/ → 0'), findsOneWidget);
      expect(find.text('No topics yet'), findsOneWidget);
      expect(
        find.text('Add the first thing you want to learn.'),
        findsOneWidget,
      );
      expect(find.byType(AddTopicButton), findsOneWidget);
      expect(find.text('Filter and sort'), findsNothing);

      await app.close();
    },
  );

  testWidgets('empty tab shows learningTabSummary and empty body', (
    tester,
  ) async {
    final app = await openList(
      tester,
      seed: (app) {
        app.learningTopics.items.add(
          aLearningTopic(
            id: 1,
            title: 'Studying',
            stage: LearningStage.learning,
          ),
        );
      },
    );

    expect(find.text('To learn · 0'), findsOneWidget);
    expect(find.text('Add the first thing you want to learn.'), findsOneWidget);

    await app.tapText('Learning');
    expect(find.text('Studying'), findsOneWidget);

    await app.tapText('Learned');
    expect(find.text('Learned · 0'), findsOneWidget);
    expect(find.text('Add the first thing you want to learn.'), findsOneWidget);

    await app.close();
  });

  testWidgets('loading shows placeholders without Add topic', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await tester.ensureVisible(find.byType(HomeLearningRow));
    await tester.pumpAndSettle();
    final hold = app.learningTopics.holdReads = Completer<void>();

    await tester.tap(find.byType(HomeLearningRow));
    await app.pumpFrames();

    expect(find.byType(ShimmerContainer), findsNWidgets(3));
    expect(find.byType(AddTopicButton), findsNothing);

    hold.complete();
    await tester.pumpAndSettle();
    expect(find.byType(AddTopicButton), findsOneWidget);

    await app.close();
  });

  testWidgets(
    'read error shows StoredDataError with Try again and Reset app, never empty state',
    (tester) async {
      seedFinishedOwner();
      final app = AppHarness(tester);
      await app.launch();
      app.learningTopics.isUnreadable = true;

      await app.tap(find.byType(HomeLearningRow));

      expect(find.byType(StoredDataError), findsOneWidget);
      expect(find.text('Could not open your memories'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.text('Reset app'), findsOneWidget);
      expect(find.text('No topics yet'), findsNothing);

      app.learningTopics.isUnreadable = false;
      await app.tapText('Try again');
      expect(find.text('No topics yet'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'row tap opens detail and Back keeps selected tab; deleted topics are absent',
    (tester) async {
      final app = await openList(
        tester,
        seed: (app) {
          app.learningTopics.items.addAll([
            aLearningTopic(
              id: 1,
              title: 'Active study',
              stage: LearningStage.learning,
            ),
            aLearningTopic(
              id: 2,
              title: 'Deleted topic',
              stage: LearningStage.learning,
            ),
          ]);
          app.learningTopics.deleted[2] = app.learningTopics.items.removeLast();
        },
      );

      await app.tapText('Learning');
      expect(find.text('Active study'), findsOneWidget);
      expect(find.text('Deleted topic'), findsNothing);

      await app.tapText('Active study');
      expect(find.text('// Stage'), findsOneWidget);

      await app.tap(find.byType(BackButton));
      final tabBar = tester.widget<TabBar>(find.byType(TabBar));
      expect(tabBar.controller!.index, LearningStage.learning.index);
      expect(find.text('Active study'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'LearningTabRequestListener selects To learn once per createdTopicId',
    (tester) async {
      final repo = FakeLearningTopicRepository()
        ..items.add(aLearningTopic(id: 1, stage: LearningStage.learned));
      final cubit = LearningListCubit(
        loadTopics: LoadLearningTopics(repo),
        watchTopics: WatchLearningTopics(repo),
        setFavorite: SetLearningTopicFavorite(repo),
      );
      addTearDown(cubit.close);
      await cubit.load();
      cubit.selectStage(LearningStage.learned);
      expect(
        (cubit.state as LearningListLoadedState).query.stage,
        LearningStage.learned,
      );

      Widget wrap(int? createdTopicId) => MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider.value(
          value: cubit,
          child: LearningTabRequestListener(
            createdTopicId: createdTopicId,
            child: const SizedBox.shrink(),
          ),
        ),
      );

      await tester.pumpWidget(wrap(10));
      expect(
        (cubit.state as LearningListLoadedState).query.stage,
        LearningStage.toLearn,
      );

      // Switching tabs and rebuilding with the same createdTopicId does not re-trigger.
      cubit.selectStage(LearningStage.learning);
      await tester.pumpWidget(wrap(10));
      expect(
        (cubit.state as LearningListLoadedState).query.stage,
        LearningStage.learning,
      );

      // A new createdTopicId selects To learn again.
      await tester.pumpWidget(wrap(11));
      expect(
        (cubit.state as LearningListLoadedState).query.stage,
        LearningStage.toLearn,
      );
    },
  );
}
