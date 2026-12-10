import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/goal_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final deleteButton = find.byTooltip(l10n.deleteAction);

  Future<AppHarness> openGoal(
    WidgetTester tester, {
    bool isOnlyGoal = false,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.goals.items.add(aGoal(id: 1, title: 'Read 24 books'));
    if (!isOnlyGoal) app.goals.items.add(aGoal(id: 2, title: 'Run 5k'));
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.goal(1));
    await tester.pumpAndSettle();
    return app;
  }

  Finder inProgressCount(String count) =>
      find.descendant(of: find.byType(Tab).first, matching: find.text(count));

  testWidgets('Delete asks with the undo note, and Cancel keeps the goal', (
    tester,
  ) async {
    final app = await openGoal(tester);
    await app.tap(deleteButton);
    expect(find.text(l10n.deleteTitle), findsOneWidget);
    expect(find.text(l10n.deleteBody), findsOneWidget);
    expect(find.text(l10n.deleteConfirm), findsOneWidget);
    expect(find.text(l10n.cancel), findsOneWidget);
    await app.tapText(l10n.cancel);
    expect(app.goals.items, hasLength(2));
    expect(find.text('Read 24 books'), findsOneWidget);
    await app.close();
  });

  testWidgets('dismissing the question deletes nothing', (tester) async {
    final app = await openGoal(tester);
    await app.tap(deleteButton);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.deleteTitle), findsNothing);
    expect(app.goals.deleted, isEmpty);
    await app.close();
  });

  testWidgets(
    'confirming opens the list without the goal and with fewer in the count',
    (tester) async {
      final app = await openGoal(tester);
      await app.tap(deleteButton);
      await app.tapText(l10n.deleteConfirm);
      expect(app.goals.deleted.keys, [1]);
      expect(find.text('Read 24 books'), findsNothing);
      expect(find.text('Run 5k'), findsOneWidget);
      expect(inProgressCount('1'), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('deleting the last goal shows the empty state', (tester) async {
    final app = await openGoal(tester, isOnlyGoal: true);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('a second confirm while deleting is ignored', (tester) async {
    final app = await openGoal(tester);
    final hold = app.goals.holdDelete = Completer<void>();
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    hold.complete();
    await tester.pumpAndSettle();
    expect(app.goals.deleted.keys, [1]);
    expect(find.text(l10n.couldNotSave), findsNothing);
    expect(find.text('Run 5k'), findsOneWidget);
    await app.close();
  });
}
