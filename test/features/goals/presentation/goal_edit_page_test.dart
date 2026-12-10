import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/entities/goal.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/features/goals/presentation/bloc/goal_form_bloc.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/goal_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final opened = DateTime(2026, 12, 5);

  Future<AppHarness> openEditor(
    WidgetTester tester, {
    Goal? goal,
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.goals.items.add(
      goal ??
          aGoal(
            id: 1,
            area: 'Personal',
            targetDate: DateTime(2026, 12, 20),
            progress: 40,
            updatedAt: opened,
          ),
    );
    arrange?.call(app);
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.goal(1));
    await tester.pumpAndSettle();
    await app.tap(find.byTooltip(l10n.editAction));
    return app;
  }

  Finder input(GoalTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );
  Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Edit opens Edit goal with the values, the chips and the slider',
    (tester) async {
      final app = await openEditor(tester);

      expect(find.text(l10n.goalsEditTitle), findsOneWidget);
      expect(find.text(l10n.saveChanges), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Read 24 books'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNWidgets(4));
      expect(
        tester.widget<ChoiceChip>(chip(l10n.goalStatusInProgress)).selected,
        isTrue,
      );
      expect(find.byType(Slider), findsOneWidget);
      expect(
        tester.widget<TextField>(input(GoalTextField.title)).autofocus,
        isFalse,
      );

      await app.close();
    },
  );

  testWidgets('a goal with milestones has no slider', (tester) async {
    final app = await openEditor(
      tester,
      goal: aGoal(
        id: 1,
        progress: 50,
        milestones: const [
          GoalMilestone(id: 7, title: 'A', isDone: true),
          GoalMilestone(id: 8, title: 'B', isDone: false),
        ],
      ),
    );

    expect(find.byType(Slider), findsNothing);

    await app.close();
  });

  testWidgets(
    'Save changes stores the goal and returns to its detail with Saved',
    (tester) async {
      final app = await openEditor(tester);

      await type(tester, input(GoalTextField.area), 'Health');
      await app.tapText(l10n.saveChanges);

      expect(app.goals.items.single.area, 'Health');
      expect(app.goals.items.single.updatedAt, isNot(opened));
      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(find.text(l10n.goalsEditTitle), findsNothing);
      expect(find.text('Health'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets('Save changes without changes closes without asking or Saved', (
    tester,
  ) async {
    final app = await openEditor(tester);

    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.goalsEditTitle), findsNothing);
    expect(find.text(l10n.discardTitle), findsNothing);
    expect(find.text(l10n.savedTitle), findsNothing);
    expect(app.goals.updated, isEmpty);
    expect(app.goals.items.single.updatedAt, opened);

    await app.close();
  });

  testWidgets('Back without changes leaves without asking', (tester) async {
    final app = await openEditor(tester);

    await pressBack(tester);

    expect(find.text(l10n.discardTitle), findsNothing);
    expect(find.text(l10n.goalsEditTitle), findsNothing);
    expect(find.text('Read 24 books'), findsOneWidget);

    await app.close();
  });

  testWidgets(
    'Cancel with changes asks; Discard returns to the goal unchanged',
    (tester) async {
      final app = await openEditor(tester);

      await type(tester, input(GoalTextField.area), 'Health');
      await app.tapText(l10n.cancel);

      expect(find.text(l10n.discardTitle), findsOneWidget);
      await app.tapText(l10n.keepEditing);

      expect(find.widgetWithText(TextField, 'Health'), findsOneWidget);
      await app.tapText(l10n.cancel);
      await app.tapText(l10n.discard);

      expect(find.text(l10n.goalsEditTitle), findsNothing);
      expect(find.text('Personal'), findsOneWidget);
      expect(app.goals.updated, isEmpty);

      await app.close();
    },
  );

  testWidgets('system back with changes asks first', (tester) async {
    final app = await openEditor(tester);

    await type(tester, input(GoalTextField.area), 'Health');
    await pressBack(tester);

    expect(find.text(l10n.discardTitle), findsOneWidget);

    await app.close();
  });

  testWidgets('a cleared title cannot be saved', (tester) async {
    final app = await openEditor(tester);

    await type(tester, input(GoalTextField.title), '');
    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.titleRequired), findsOneWidget);
    expect(app.goals.updated, isEmpty);

    await app.close();
  });

  testWidgets('a changed past date asks first', (tester) async {
    final app = await openEditor(tester);

    await app.tapText('20 Dec 2026');
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('4')),
    );
    await app.tapText('OK');
    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.goalPastDateTitle), findsOneWidget);
    await app.tapText(l10n.goalPastDateSave);

    expect(app.goals.items.single.targetDate, DateTime(2026, 12, 4));

    await app.close();
  });

  testWidgets('a failed save keeps the entries', (tester) async {
    final app = await openEditor(
      tester,
      arrange: (app) => app.goals.updateFailure = FailureKind.saveFailed,
    );

    await type(tester, input(GoalTextField.area), 'Health');
    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.text(l10n.goalsEditTitle), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Health'), findsOneWidget);

    await app.close();
  });

  testWidgets('a goal deleted meanwhile is gone', (tester) async {
    final app = await openEditor(tester);

    await type(tester, input(GoalTextField.area), 'Health');
    app.goals.items.clear();
    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.goneTitle), findsOneWidget);
    expect(find.text(l10n.backToList), findsOneWidget);

    await app.close();
  });

  testWidgets('a save at 100% asks to mark the goal done', (tester) async {
    final app = await openEditor(tester);

    await tester.ensureVisible(find.byType(Slider));
    await tester.pumpAndSettle();
    final rect = tester.getRect(find.byType(Slider));
    await tester.tapAt(Offset(rect.right - 1, rect.center.dy));
    await tester.pumpAndSettle();
    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.goalDoneQuestionTitle), findsOneWidget);
    await app.tapText(l10n.goalMarkDone);

    expect(app.goals.items.single.status, GoalStatus.done);
    expect(find.text(l10n.goalReached), findsOneWidget);

    await app.close();
  });

  testWidgets('the Done chip makes the goal Done', (tester) async {
    final app = await openEditor(tester);

    await app.tap(chip(l10n.goalStatusDone));
    await app.tapText(l10n.saveChanges);

    expect(app.goals.items.single.status, GoalStatus.done);
    expect(app.goals.items.single.progress, 100);
    expect(find.text(l10n.goalReached), findsOneWidget);

    await app.close();
  });

  testWidgets('the Abandoned chip sets the goal aside', (tester) async {
    final app = await openEditor(tester);

    await app.tap(chip(l10n.goalStatusAbandoned));
    await app.tapText(l10n.saveChanges);

    expect(app.goals.items.single.status, GoalStatus.abandoned);
    expect(find.text(l10n.goalSetAside), findsOneWidget);

    await app.close();
  });

  testWidgets('an abandoned goal can be planned again', (tester) async {
    final app = await openEditor(
      tester,
      goal: aGoal(id: 1, status: GoalStatus.abandoned, progress: 20),
    );

    await app.tap(chip(l10n.goalStatusPlanned));
    await app.tapText(l10n.saveChanges);

    expect(app.goals.items.single.status, GoalStatus.planned);

    await app.close();
  });
}
