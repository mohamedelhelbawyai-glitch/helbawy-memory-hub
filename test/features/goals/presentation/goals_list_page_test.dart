import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/presentation/widgets/goals_skeleton.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/goal_overview/presentation/widgets/goal_summary_row.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/goal_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(AppNavigationBar)));

  Future<void> go(WidgetTester tester, String location) async {
    routerOf(tester).go(location);
    await tester.pumpAndSettle();
  }

  Future<AppHarness> openList(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
    String location = AppRoutes.goals,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    await go(tester, location);
    return app;
  }

  Finder tab(String text) =>
      find.descendant(of: find.byType(Tab), matching: find.text(text));

  void seedEachStatus(AppHarness app) => app.goals.items.addAll([
    aGoal(id: 1, title: 'Run A', updatedAt: DateTime(2026, 12, 4)),
    aGoal(id: 2, title: 'Run B', updatedAt: DateTime(2026, 12, 3)),
    aGoal(id: 3, title: 'Plan A', status: GoalStatus.planned),
    aGoal(id: 4, title: 'Done A', status: GoalStatus.done),
  ]);

  testWidgets('heads the list and keeps the bottom tabs', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.goals.items.add(aGoal()),
    );

    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text(l10n.goalsTitle), findsWidgets);
    expect(find.textContaining('ls goals/'), findsOneWidget);
    expect(find.text(l10n.goalsTagline), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsOneWidget);
    await app.close();
  });

  testWidgets('tabs show every status with its count, In progress first', (
    tester,
  ) async {
    final app = await openList(tester, arrange: seedEachStatus);

    for (final label in ['In progress', 'Planned', 'Done', 'Abandoned']) {
      expect(tab(label), findsOneWidget);
    }
    expect(tab('2'), findsOneWidget);
    expect(tab('1'), findsNWidgets(2));
    expect(tab('0'), findsOneWidget);
    expect(
      tester.getTopLeft(tab('In progress')).dx,
      lessThan(tester.getTopLeft(tab('Planned')).dx),
    );
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
    await app.close();
  });

  testWidgets('shows the In progress rows newest updated first', (
    tester,
  ) async {
    final app = await openList(tester, arrange: seedEachStatus);

    expect(find.byType(GoalSummaryRow), findsNWidgets(2));
    expect(find.text('Plan A'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Run A')).dy,
      lessThan(tester.getTopLeft(find.text('Run B')).dy),
    );
    await app.close();
  });

  testWidgets('tapping a tab shows that status', (tester) async {
    final app = await openList(tester, arrange: seedEachStatus);
    await app.tap(tab('Planned'));

    expect(find.text('Plan A'), findsOneWidget);
    expect(find.text('Run A'), findsNothing);
    await app.close();
  });

  testWidgets('the address of a saved goal selects its tab', (tester) async {
    final app = await openList(
      tester,
      arrange: seedEachStatus,
      location: AppRoutes.goalsShowing(GoalStatus.planned, goalId: 3),
    );

    expect(find.text('Plan A'), findsOneWidget);
    expect(find.text('Run A'), findsNothing);
    await app.close();
  });

  testWidgets('no goals shows the empty state with zero counts and no search', (
    tester,
  ) async {
    final app = await openList(tester);

    expect(find.text(r'$ ls goals/ → 0'), findsOneWidget);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);
    expect(find.text(l10n.goalsEmptyBody), findsOneWidget);
    expect(find.text(l10n.goalsAdd), findsOneWidget);
    expect(tab('0'), findsNWidgets(4));
    expect(find.byType(TextField), findsNothing);
    await app.close();
  });

  testWidgets('an empty tab says so', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.goals.items.add(aGoal()),
    );
    await app.tap(tab('Planned'));

    expect(find.text(l10n.goalsTabSummary('Planned', 0)), findsOneWidget);
    expect(find.text(l10n.goalsEmptyBody), findsOneWidget);
    expect(find.text(l10n.goalsEmptyTitle), findsNothing);
    await app.close();
  });

  testWidgets('shows placeholders and no Add goal while reading', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    final hold = app.goals.holdReads = Completer<void>();
    routerOf(tester).go(AppRoutes.goals);
    await app.pumpFrames();

    expect(find.byType(GoalsSkeleton), findsOneWidget);
    expect(find.text(l10n.goalsAdd), findsNothing);
    hold.complete();
    await tester.pumpAndSettle();
    await app.close();
  });

  testWidgets('an unreadable store shows the error, never the empty state', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.goals.isUnreadable = true,
    );

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text(l10n.goalsEmptyTitle), findsNothing);
    expect(find.text(l10n.goalsAdd), findsNothing);
    expect(find.text(l10n.retry), findsOneWidget);
    await app.tap(find.text(l10n.resetApp));
    expect(find.text(l10n.resetTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('Try again reads the goals again', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.goals
        ..isUnreadable = true
        ..items.add(aGoal(title: 'Run A')),
    );
    app.goals.isUnreadable = false;
    await app.tap(find.text(l10n.retry));

    expect(find.text('Run A'), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping a row opens the goal', (tester) async {
    final app = await openList(tester, arrange: seedEachStatus);
    final router = routerOf(tester);
    await tester.tap(find.text('Run A'));
    await tester.pumpAndSettle();

    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      AppRoutes.goal(1),
    );
    await app.close();
  });

  testWidgets('the star toggles without opening the goal or reordering', (
    tester,
  ) async {
    final app = await openList(tester, arrange: seedEachStatus);
    await app.tap(find.byTooltip(l10n.goalFavoriteAdd).first);

    expect(find.byTooltip(l10n.goalFavoriteRemove), findsOneWidget);
    expect(app.goals.items.first.isFavorite, isTrue);
    expect(find.text(l10n.goalsAdd), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Run A')).dy,
      lessThan(tester.getTopLeft(find.text('Run B')).dy),
    );
    await app.close();
  });

  testWidgets('a star that cannot be saved is put back with a message', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.goals
        ..items.add(aGoal())
        ..favoriteFailure = FailureKind.saveFailed,
    );
    await app.tap(find.byTooltip(l10n.goalFavoriteAdd));

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.byTooltip(l10n.goalFavoriteAdd), findsOneWidget);
    await app.close();
  });
}
