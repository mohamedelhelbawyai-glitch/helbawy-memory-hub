import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/features/goals/presentation/widgets/goals_skeleton.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/widgets/app_icon.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';
import 'package:my_hub/shared/widgets/tag_pill.dart';

import 'package:my_hub/utils/assets/app_assets_icons.dart';
import 'package:my_hub/utils/style/theme_context.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/goal_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  void go(WidgetTester tester, String location) =>
      GoRouter.of(tester.element(find.byType(AppNavigationBar))).go(location);

  Future<AppHarness> openGoal(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
    int id = 1,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    go(tester, AppRoutes.goal(id));
    await tester.pumpAndSettle();
    return app;
  }

  const milestones = [
    GoalMilestone(id: 11, title: 'One', isDone: true),
    GoalMilestone(id: 12, title: 'Two', isDone: false),
    GoalMilestone(id: 13, title: 'Three', isDone: false),
  ];

  Slider slider(WidgetTester tester) =>
      tester.widget<Slider>(find.byType(Slider));

  Future<void> slideToEnd(AppHarness app, WidgetTester tester) async {
    final rect = tester.getRect(find.byType(Slider));
    await tester.tapAt(Offset(rect.right - 1, rect.center.dy));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the goal with its badge, title, tags and facts', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(
        aGoal(tags: ['books', 'habits'], targetDate: DateTime(2026, 12, 15)),
      ),
    );

    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text(l10n.goalsTitle), findsNWidgets(2));
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Read 24 books'), findsOneWidget);
    expect(find.widgetWithText(TagPill, 'books'), findsOneWidget);
    expect(find.widgetWithText(TagPill, 'habits'), findsOneWidget);
    expect(find.text('// Area'), findsOneWidget);
    expect(find.text('Personal'), findsOneWidget);
    expect(find.text('// Target date'), findsOneWidget);
    expect(find.text('15 Dec 2026 · 10 days left'), findsOneWidget);
    expect(find.text('// Progress'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text(l10n.goalProgressHelp), findsOneWidget);
    expect(find.byTooltip(l10n.goalFavoriteAdd), findsOneWidget);
    await app.close();
  });

  testWidgets('leaves out what is empty and shows a dash for no area or date', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(area: null)),
    );

    expect(find.text('—'), findsNWidgets(2));
    expect(find.byType(TagPill), findsNothing);
    expect(find.text('// Why it matters'), findsNothing);
    expect(find.text('// Milestones'), findsNothing);
    await app.close();
  });

  testWidgets('shows why it matters when filled', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(whyItMatters: 'To grow')),
    );

    expect(find.text('// Why it matters'), findsOneWidget);
    expect(find.text('To grow'), findsOneWidget);
    await app.close();
  });

  testWidgets('a target date today says Due today', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(targetDate: DateTime(2026, 12, 5))),
    );

    expect(find.text('5 Dec 2026 · Due today'), findsOneWidget);
    await app.close();
  });

  testWidgets('a passed target date says how long overdue', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(targetDate: DateTime(2026, 12, 2))),
    );

    expect(find.text('2 Dec 2026 · Overdue by 3 days'), findsOneWidget);
    await app.close();
  });

  testWidgets(
    'a Done goal shows the date alone, Goal reached and no slider use',
    (tester) async {
      final app = await openGoal(
        tester,
        arrange: (app) => app.goals.items.add(
          aGoal(
            status: GoalStatus.done,
            progress: 100,
            targetDate: DateTime(2026, 12, 2),
          ),
        ),
      );

      expect(find.text('2 Dec 2026'), findsOneWidget);
      expect(find.text(l10n.goalReached), findsOneWidget);
      expect(slider(tester).onChanged, isNull);
      await app.close();
    },
  );

  testWidgets('Goal reached shows a check in the success colour', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(status: GoalStatus.done, progress: 100)),
    );

    final success = tester.element(find.text(l10n.goalReached)).colors.success;
    final check = tester.widget<AppIcon>(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppIcon && widget.assetPath == AppAssetsIcons.circleCheck,
      ),
    );
    expect(check.color, success);
    expect(
      tester.widget<Text>(find.text(l10n.goalReached)).style?.color,
      success,
    );
    await app.close();
  });

  testWidgets('an Abandoned goal says it was set aside and the slider is off', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(status: GoalStatus.abandoned)),
    );

    expect(find.text(l10n.goalSetAside), findsOneWidget);
    expect(slider(tester).onChanged, isNull);
    await app.close();
  });

  testWidgets('You set this goal aside is the muted label line', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(status: GoalStatus.abandoned)),
    );

    final context = tester.element(find.text(l10n.goalSetAside));
    final style = tester.widget<Text>(find.text(l10n.goalSetAside)).style;
    expect(style?.fontSize, context.typography.label.fontSize);
    expect(style?.fontFamily, context.typography.label.fontFamily);
    expect(style?.color, context.colors.mutedForeground);
    await app.close();
  });

  testWidgets('the slider saves on release and moves Planned to In progress', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(status: GoalStatus.planned, progress: 0)),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await gesture.moveBy(const Offset(4, 0));
    await tester.pump();
    expect(app.goals.tracked, isEmpty);
    await gesture.up();
    await tester.pumpAndSettle();

    expect(app.goals.tracked.single.progress, 50);
    expect(app.goals.items.single.status, GoalStatus.inProgress);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);
    await app.close();
  });

  testWidgets('milestones lock the slider and set progress', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(milestones: milestones, progress: 33)),
    );

    expect(slider(tester).onChanged, isNull);
    expect(find.text(l10n.goalProgressByMilestones), findsOneWidget);
    expect(find.text('// Milestones'), findsOneWidget);
    expect(find.text(l10n.goalMilestonesDone(1, 3)), findsOneWidget);
    await app.close();
  });

  testWidgets('ticking a milestone saves and recomputes progress', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) =>
          app.goals.items.add(aGoal(milestones: milestones, progress: 33)),
    );

    await app.tap(find.widgetWithText(CheckboxListTile, 'Two'));
    expect(app.goals.tracked.single.progress, 67);
    expect(find.text(l10n.goalMilestonesDone(2, 3)), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    await app.close();
  });

  testWidgets('milestones can still be ticked on a Done goal', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(
        aGoal(status: GoalStatus.done, progress: 33, milestones: milestones),
      ),
    );

    await app.tap(find.widgetWithText(CheckboxListTile, 'One'));
    expect(app.goals.tracked.single.progress, 0);
    expect(app.goals.items.single.status, GoalStatus.done);
    await app.close();
  });

  testWidgets('a failed save puts the slider back and says so', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) {
        app.goals.items.add(aGoal());
        app.goals.trackingFailure = FailureKind.saveFailed;
      },
    );

    await app.tap(find.byType(Slider));
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(slider(tester).value, 40);
    expect(find.text('40%'), findsOneWidget);
    await app.close();
  });

  testWidgets('reaching 100% asks, and Mark as Done makes the goal Done', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(progress: 95)),
    );

    await slideToEnd(app, tester);
    expect(find.text(l10n.goalDoneQuestionTitle), findsOneWidget);
    await app.tapText(l10n.goalMarkDone);
    expect(app.goals.items.single.status, GoalStatus.done);
    expect(find.text(l10n.goalReached), findsOneWidget);
    await app.close();
  });

  testWidgets('Not now keeps the status', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(progress: 95)),
    );

    await slideToEnd(app, tester);
    await app.tapText(l10n.goalNotNow);
    expect(app.goals.markedDone, isEmpty);
    expect(app.goals.items.single.status, GoalStatus.inProgress);
    expect(find.text('100%'), findsOneWidget);
    await app.close();
  });

  testWidgets('dismissing the question keeps the status', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(progress: 95)),
    );

    await slideToEnd(app, tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text(l10n.goalDoneQuestionTitle), findsNothing);
    expect(app.goals.markedDone, isEmpty);
    await app.close();
  });

  testWidgets('shows placeholders while reading', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.goals.items.add(aGoal());
    await app.launch();
    app.goals.holdReads = Completer();
    go(tester, AppRoutes.goal(1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GoalsSkeleton), findsOneWidget);
    app.goals.holdReads!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Read 24 books'), findsOneWidget);
    await app.close();
  });

  testWidgets('a read error offers Try again', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.goals.items.add(aGoal());
    await app.launch();
    app.goals.isUnreadable = true;
    go(tester, AppRoutes.goal(1));
    await tester.pumpAndSettle();

    expect(find.byType(StoredDataError), findsOneWidget);
    app.goals.isUnreadable = false;
    await app.tapText(l10n.retry);
    expect(find.text('Read 24 books'), findsOneWidget);
    await app.close();
  });

  testWidgets('a missing goal is gone and Back to list opens Goals', (
    tester,
  ) async {
    final app = await openGoal(tester, id: 999);

    expect(find.text(l10n.goneTitle), findsOneWidget);
    await app.tapText(l10n.backToList);
    expect(find.text(l10n.goalsTagline), findsOneWidget);
    await app.close();
  });

  testWidgets('the star toggles and is stored', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(aGoal()),
    );

    await app.tap(find.byTooltip(l10n.goalFavoriteAdd));
    expect(find.byTooltip(l10n.goalFavoriteRemove), findsOneWidget);
    expect(app.goals.items.single.isFavorite, isTrue);
    await app.close();
  });

  testWidgets('a failed star reverts and says so', (tester) async {
    final app = await openGoal(
      tester,
      arrange: (app) {
        app.goals.items.add(aGoal());
        app.goals.favoriteFailure = FailureKind.saveFailed;
      },
    );

    await app.tap(find.byTooltip(l10n.goalFavoriteAdd));
    expect(find.byTooltip(l10n.goalFavoriteAdd), findsOneWidget);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    await app.close();
  });

  testWidgets('answering the Done question after leaving the goal is safe', (
    tester,
  ) async {
    final app = await openGoal(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(progress: 95)),
    );
    await slideToEnd(app, tester);
    expect(find.text(l10n.goalDoneQuestionTitle), findsOneWidget);

    go(tester, AppRoutes.home);
    await tester.pumpAndSettle();
    await app.tapText(l10n.goalMarkDone);

    expect(tester.takeException(), isNull);
    expect(app.goals.markedDone, isEmpty);
    await app.close();
  });
}
