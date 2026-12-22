import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/presentation/bloc/goal_form_bloc.dart';
import 'package:my_hub/features/goals/presentation/widgets/goal_milestone_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/goal_overview/presentation/widgets/goal_summary_row.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/goal_fakes.dart';

const _away = Duration(minutes: 2);
const _brief = Duration(seconds: 10);
const _lockTitle = 'Enter your PIN';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> unlocked(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    await app.enterPin('1234');
    return app;
  }

  Future<void> openGoals(AppHarness app) => app.tap(find.byType(HomeGoalsRow));

  Future<void> openForm(AppHarness app) async {
    await openGoals(app);
    await app.tapText(l10n.goalsAdd);
  }

  Finder titleField() => find.descendant(
    of: find.byKey(const ValueKey(GoalTextField.title)),
    matching: find.byType(TextField),
  );

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> pickDay(AppHarness app, WidgetTester tester, String day) async {
    await app.tapText(l10n.datePick);
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text(day)),
    );
    await app.tapText('OK');
  }

  final milestoneRows = find.byType(GoalMilestoneRow);

  Future<void> addMilestone(
    AppHarness app,
    WidgetTester tester,
    String title, {
    bool isDone = false,
  }) async {
    await app.tapText(l10n.goalMilestoneAdd);
    final row = milestoneRows.at(tester.widgetList(milestoneRows).length - 1);
    if (title.isNotEmpty) {
      await type(
        tester,
        find.descendant(of: row, matching: find.byType(TextField)),
        title,
      );
    }
    if (isDone) {
      await app.tap(find.descendant(of: row, matching: find.byType(Checkbox)));
    }
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<TabBar>(find.byType(TabBar)).controller!.index;

  Finder tab(String text) =>
      find.descendant(of: find.byType(Tab), matching: find.text(text));

  Future<void> slideToEnd(WidgetTester tester) async {
    final rect = tester.getRect(find.byType(Slider));
    await tester.tapAt(Offset(rect.right - 1, rect.center.dy));
    await tester.pumpAndSettle();
  }

  testWidgets('a goal from Home with a past date is tracked to Done', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, titleField(), 'Run 5k');
    await pickDay(app, tester, '4');
    await app.tapText(l10n.save);
    expect(find.text(l10n.goalPastDateTitle), findsOneWidget);
    await app.tapText(l10n.goalPastDateSave);
    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(selectedTab(tester), GoalStatus.planned.index);
    await app.dismissSnackBar();
    await app.tapText('Run 5k');
    expect(find.text('Planned'), findsOneWidget);
    await app.tap(find.byType(Slider));
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    await slideToEnd(tester);
    expect(find.text(l10n.goalDoneQuestionTitle), findsOneWidget);
    await app.tapText(l10n.goalMarkDone);
    expect(find.text(l10n.goalReached), findsOneWidget);
    await app.tap(find.byType(BackButton));
    expect(selectedTab(tester), GoalStatus.planned.index);
    expect(find.text('Run 5k'), findsNothing);
    await app.tap(tab('Done'));
    expect(find.text('Run 5k'), findsOneWidget);
    expect(app.goals.items.single.status, GoalStatus.done);
    await app.close();
  });

  testWidgets('milestones on a new goal count only those with a title', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, titleField(), 'Learn');
    await addMilestone(app, tester, 'One', isDone: true);
    await addMilestone(app, tester, 'Two');
    await addMilestone(app, tester, '');
    await app.tapText(l10n.save);
    final goal = app.goals.items.single;
    expect(goal.milestones.map((milestone) => milestone.title), ['One', 'Two']);
    expect(goal.progress, 50);
    await app.dismissSnackBar();
    await app.tapText('Learn');
    expect(find.text(l10n.goalMilestonesDone(1, 2)), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    await app.close();
  });

  testWidgets(
    'a star set on the list shows on the detail and keeps the order',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) => app.goals.items.addAll([
          aGoal(id: 1, title: 'Alpha', updatedAt: DateTime(2026, 12, 4)),
          aGoal(id: 2, title: 'Beta', updatedAt: DateTime(2026, 12, 3)),
        ]),
      );
      await openGoals(app);
      await app.tap(
        find.descendant(
          of: find.widgetWithText(GoalSummaryRow, 'Beta'),
          matching: find.byTooltip(l10n.goalFavoriteAdd),
        ),
      );
      expect(
        tester.getTopLeft(find.text('Alpha')).dy,
        lessThan(tester.getTopLeft(find.text('Beta')).dy),
      );
      await app.tapText('Beta');
      expect(find.byTooltip(l10n.goalFavoriteRemove), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('Home counts a new goal', (tester) async {
    final app = await unlocked(tester);
    expect(find.text(l10n.itemCount(0)), findsNWidgets(5));
    await openForm(app);
    await type(tester, titleField(), 'Count me');
    await app.tapText(l10n.save);
    await app.dismissSnackBar();
    await app.tap(find.byType(BackButton));
    expect(find.text(l10n.itemCount(1)), findsOneWidget);
    await app.close();
  });

  testWidgets('form entries survive the background and the app lock', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, titleField(), 'Keep me');
    await app.background(_brief);
    expect(find.text(_lockTitle), findsNothing);
    expect(find.text('Keep me'), findsOneWidget);
    await app.background(_away);
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.text('Keep me'), findsNothing);
    await app.enterPin('1234');
    expect(find.text(l10n.goalsNewTitle), findsOneWidget);
    expect(find.text('Keep me'), findsOneWidget);
    await app.close();
  });

  testWidgets('everything works offline: nothing here uses a network', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openForm(app);
    await type(tester, titleField(), 'Offline');
    await app.tapText(l10n.save);
    await app.dismissSnackBar();
    await app.tapText('Offline');
    await app.tap(find.byType(Slider));
    expect(app.goals.items.single.progress, 50);
    expect(app.links.opened, isEmpty);
    await app.close();
  });

  testWidgets(
    'Edit with changes saves and moves Updated at; unchanged edit writes nothing',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) => app.goals.items.add(
          aGoal(id: 1, title: 'Alpha', updatedAt: DateTime(2026, 12, 1)),
        ),
      );
      await openGoals(app);
      await app.tapText('Alpha');
      await app.tap(find.byTooltip(l10n.editAction));
      await type(tester, titleField(), 'Alpha 2');
      await app.tapText(l10n.saveChanges);
      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(app.goals.items.single.title, 'Alpha 2');
      expect(
        app.goals.items.single.updatedAt.isAfter(DateTime(2026, 12, 1)),
        isTrue,
      );
      await app.dismissSnackBar();
      await app.tap(find.byTooltip(l10n.editAction));
      await app.tapText(l10n.saveChanges);
      expect(find.text(l10n.savedTitle), findsNothing);
      expect(app.goals.updated, hasLength(1));
      expect(find.text('Alpha 2'), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('the status chips set a goal aside and plan it again', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(id: 1, title: 'Alpha')),
    );
    await openGoals(app);
    await app.tapText('Alpha');
    await app.tap(find.byTooltip(l10n.editAction));
    await app.tap(find.widgetWithText(ChoiceChip, l10n.goalStatusAbandoned));
    await app.tapText(l10n.saveChanges);
    expect(find.text(l10n.goalSetAside), findsOneWidget);
    expect(app.goals.items.single.status, GoalStatus.abandoned);
    await app.dismissSnackBar();
    await app.tap(find.byTooltip(l10n.editAction));
    await app.tap(find.widgetWithText(ChoiceChip, l10n.goalStatusPlanned));
    await app.tapText(l10n.saveChanges);
    expect(find.text(l10n.goalSetAside), findsNothing);
    expect(app.goals.items.single.status, GoalStatus.planned);
    await app.close();
  });

  testWidgets(
    'detail Back keeps the tab, search and sort; opening from Home resets search and filters but keeps the sort',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) => app.goals.items.addAll([
          aGoal(id: 1, title: 'Plan B', status: GoalStatus.planned),
          aGoal(id: 2, title: 'Plan A', status: GoalStatus.planned),
        ]),
      );
      await openGoals(app);
      await app.tap(tab(l10n.goalStatusPlanned));
      await type(tester, find.byType(TextField), 'plan');
      await tester.pumpAndSettle();
      await app.tap(find.textContaining(l10n.listFilterSort));
      await app.tapText(l10n.sortFieldTitle);
      await app.tapText(l10n.listShowCount(2));
      await app.tapText('Plan B');
      await app.tap(find.byType(BackButton));
      expect(selectedTab(tester), GoalStatus.planned.index);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'plan',
      );
      expect(
        find.widgetWithText(
          InputChip,
          l10n.listSortChip('${l10n.sortFieldTitle} · ${l10n.sortAscending}'),
        ),
        findsOneWidget,
      );
      await app.tap(find.byType(BackButton));
      await openGoals(app);
      expect(selectedTab(tester), GoalStatus.inProgress.index);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      expect(find.byType(InputChip), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('a star from Home shows on the list and the detail', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.goals.items.add(aGoal(id: 1, title: 'Alpha')),
    );
    await app.tap(find.byTooltip(l10n.goalFavoriteAdd));
    expect(app.goals.items.single.isFavorite, isTrue);
    await openGoals(app);
    expect(find.byTooltip(l10n.goalFavoriteRemove), findsOneWidget);
    await app.tapText('Alpha');
    expect(find.byTooltip(l10n.goalFavoriteRemove), findsOneWidget);
    await app.close();
  });

  testWidgets(
    'deleting a goal in progress leaves Home and Undo brings it back',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) => app.goals.items.add(aGoal(id: 1, title: 'Alpha')),
      );
      final onHome = find.widgetWithText(GoalSummaryRow, 'Alpha');
      expect(onHome, findsOneWidget);
      await openGoals(app);
      await app.tapText('Alpha');
      await app.tap(find.byTooltip(l10n.deleteAction));
      await tester.tap(find.text(l10n.deleteConfirm));
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.widgetWithText(GoalSummaryRow, 'Alpha', skipOffstage: false),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(TextButton, l10n.undo));
      await tester.pumpAndSettle();
      expect(app.goals.items.single.title, 'Alpha');
      await app.tap(find.byType(BackButton));
      await app.tap(find.byType(BackButton));
      expect(onHome, findsOneWidget);
      await app.close();
    },
  );

  testWidgets(
    'a restart keeps every field, milestone order and tick, tag, star and status',
    (tester) async {
      final app = await unlocked(tester);
      await openForm(app);
      await type(tester, titleField(), 'Keep');
      await addMilestone(app, tester, 'One', isDone: true);
      await addMilestone(app, tester, 'Two');
      await type(
        tester,
        find.descendant(
          of: find.byType(TagEditor),
          matching: find.byType(TextField),
        ),
        'books',
      );
      await app.tapText(l10n.tagAdd);
      await app.tapText(l10n.save);
      await app.dismissSnackBar();
      await app.tapText('Keep');
      await app.tap(find.byTooltip(l10n.goalFavoriteAdd));
      final before = app.goals.items.single;
      await app.launch();
      await app.enterPin('1234');
      final after = app.goals.items.single;
      expect(after.title, before.title);
      expect(after.status, before.status);
      expect(after.progress, 50);
      expect(after.isFavorite, isTrue);
      expect(after.tags, ['books']);
      expect(
        [
          for (final milestone in after.milestones)
            (milestone.title, milestone.isDone),
        ],
        [('One', true), ('Two', false)],
      );
      await openGoals(app);
      await app.tapText('Keep');
      expect(
        tester.getTopLeft(find.text('One')).dy,
        lessThan(tester.getTopLeft(find.text('Two')).dy),
      );
      expect(find.byTooltip(l10n.goalFavoriteRemove), findsOneWidget);
      expect(find.text('books'), findsOneWidget);
      await app.close();
    },
  );
}
