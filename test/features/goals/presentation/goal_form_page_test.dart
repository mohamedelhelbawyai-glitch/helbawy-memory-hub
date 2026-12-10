import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/presentation/bloc/goal_form_bloc.dart';
import 'package:my_hub/features/goals/presentation/widgets/goal_milestone_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/storage_full_banner.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> openForm(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.goals);
    await tester.pumpAndSettle();
    await app.tapText(l10n.goalsAdd);
    return app;
  }

  Finder input(GoalTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  final rows = find.byType(GoalMilestoneRow);

  Finder inRow(int index, Finder matching) =>
      find.descendant(of: rows.at(index), matching: matching);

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

  Future<void> addMilestone(
    AppHarness app,
    WidgetTester tester,
    String title, {
    bool isDone = false,
  }) async {
    await app.tapText(l10n.goalMilestoneAdd);
    final index = tester.widgetList(rows).length - 1;
    await type(tester, inRow(index, find.byType(TextField)), title);
    if (isDone) {
      await app.tap(inRow(index, find.byType(Checkbox)));
    }
  }

  int selectedTab(WidgetTester tester) =>
      tester.widget<TabBar>(find.byType(TabBar)).controller!.index;

  testWidgets('opens New goal with its fields, no status and no slider', (
    tester,
  ) async {
    final app = await openForm(tester);

    expect(find.text(l10n.goalsNewTitle), findsOneWidget);
    for (final label in [
      l10n.fieldTitle,
      l10n.fieldWhyItMatters,
      l10n.fieldArea,
      l10n.fieldTargetDate,
      l10n.fieldMilestones,
      l10n.fieldTags,
    ]) {
      expect(find.textContaining(label), findsWidgets);
    }
    expect(find.textContaining(l10n.fieldOptional), findsWidgets);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(AppNavigationBar), findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(
      tester.widget<TextField>(input(GoalTextField.title)).autofocus,
      isTrue,
    );
    expect(find.text(l10n.goalMilestonesEmpty), findsOneWidget);

    await app.close();
  });

  testWidgets('the title stops at 80 characters', (tester) async {
    final app = await openForm(tester);

    await type(tester, input(GoalTextField.title), 'x' * 90);
    expect(
      tester.widget<TextField>(input(GoalTextField.title)).controller!.text,
      hasLength(80),
    );
    expect(find.text('\u206680 / 80\u2069'), findsOneWidget);

    await app.close();
  });

  testWidgets('a target date can be set and cleared', (tester) async {
    final app = await openForm(tester);

    await pickDay(app, tester, '20');
    expect(find.text(l10n.datePick), findsNothing);
    await app.tap(find.byTooltip(l10n.dateClear));
    expect(find.text(l10n.datePick), findsOneWidget);

    await app.close();
  });

  testWidgets('tags can be added and removed', (tester) async {
    final app = await openForm(tester);

    await type(
      tester,
      find.descendant(
        of: find.byType(TagEditor),
        matching: find.byType(TextField),
      ),
      'books',
    );
    await app.tapText(l10n.tagAdd);
    expect(find.text('books'), findsOneWidget);
    await app.tap(find.byTooltip('${l10n.tagRemove}: books'));
    expect(find.text('books'), findsNothing);

    await app.close();
  });

  testWidgets('an empty title cannot be saved', (tester) async {
    final app = await openForm(tester);

    await app.tapText(l10n.save);
    expect(find.text(l10n.titleRequired), findsOneWidget);
    expect(find.text(l10n.goalsNewTitle), findsOneWidget);
    expect(app.goals.created, isEmpty);

    await app.close();
  });

  testWidgets('a past date asks first and Save anyway saves', (tester) async {
    final app = await openForm(tester);

    await type(tester, input(GoalTextField.title), 'Read');
    await pickDay(app, tester, '4');
    await app.tapText(l10n.save);
    expect(find.text(l10n.goalPastDateTitle), findsOneWidget);
    await app.tapText(l10n.goalPastDateSave);
    expect(app.goals.items.single.targetDate, DateTime(2026, 12, 4));

    await app.close();
  });

  testWidgets('Change date keeps the entries and saves nothing', (
    tester,
  ) async {
    final app = await openForm(tester);

    await type(tester, input(GoalTextField.title), 'Read');
    await pickDay(app, tester, '4');
    await app.tapText(l10n.save);
    expect(find.text(l10n.goalPastDateTitle), findsOneWidget);
    await app.tapText(l10n.goalPastDateChange);
    expect(app.goals.created, isEmpty);
    expect(find.text(l10n.goalsNewTitle), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);

    await app.close();
  });

  testWidgets('Cancel with changes asks before discarding', (tester) async {
    final app = await openForm(tester);

    await type(tester, input(GoalTextField.title), 'Keep me');
    await app.tapText(l10n.cancel);
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.keepEditing);
    expect(find.text('Keep me'), findsOneWidget);
    await app.tapText(l10n.cancel);
    await app.tapText(l10n.discard);
    expect(app.goals.created, isEmpty);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);

    await app.close();
  });

  testWidgets('Back without changes leaves without asking', (tester) async {
    final app = await openForm(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardTitle), findsNothing);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);

    await app.close();
  });

  testWidgets('system back with changes asks first', (tester) async {
    final app = await openForm(tester);

    await type(tester, input(GoalTextField.area), 'Personal');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardTitle), findsOneWidget);

    await app.close();
  });

  testWidgets('a full device shows the banner and keeps the entries', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.goals.createFailure = FailureKind.storageFull,
    );

    await type(tester, input(GoalTextField.title), 'Read');
    await app.tapText(l10n.save);
    expect(find.byType(StorageFullBanner), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);

    await app.close();
  });

  testWidgets('another failure says Could not save', (tester) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.goals.createFailure = FailureKind.saveFailed,
    );

    await type(tester, input(GoalTextField.title), 'Read');
    await app.tapText(l10n.save);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);

    await app.close();
  });

  testWidgets('Save is disabled while saving', (tester) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.goals.holdSave = Completer(),
    );

    await type(tester, input(GoalTextField.title), 'Read');
    await app.tapText(l10n.save);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, l10n.save))
          .onPressed,
      isNull,
    );
    app.goals.holdSave!.complete();
    await tester.pumpAndSettle();

    await app.close();
  });

  testWidgets('a saved goal shows Saved and its tab on the list', (
    tester,
  ) async {
    final app = await openForm(tester);

    await type(tester, input(GoalTextField.title), 'Read');
    await app.tapText(l10n.save);
    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(selectedTab(tester), GoalStatus.planned.index);

    await app.close();
  });

  testWidgets('a save at 100% asks to mark the goal done', (tester) async {
    final app = await openForm(tester);

    await type(tester, input(GoalTextField.title), 'Read');
    await addMilestone(app, tester, 'One', isDone: true);
    await app.tapText(l10n.save);
    expect(find.text(l10n.goalDoneQuestionTitle), findsOneWidget);
    await app.tapText(l10n.goalMarkDone);
    expect(app.goals.items.single.status, GoalStatus.done);
    expect(selectedTab(tester), GoalStatus.done.index);

    await app.close();
  });

  testWidgets('Add milestone adds a row with a checkbox and a title', (
    tester,
  ) async {
    final app = await openForm(tester);

    await app.tapText(l10n.goalMilestoneAdd);
    expect(rows, findsOneWidget);
    expect(inRow(0, find.byType(Checkbox)), findsOneWidget);
    expect(inRow(0, find.byType(TextField)), findsOneWidget);
    expect(find.text(l10n.goalMilestonesEmpty), findsNothing);

    await app.close();
  });

  testWidgets('move buttons are off at the ends and reorder', (tester) async {
    final app = await openForm(tester);

    await addMilestone(app, tester, 'One');
    await addMilestone(app, tester, 'Two');
    IconButton button(int row, String tooltip) => tester.widget<IconButton>(
      find
          .ancestor(
            of: inRow(row, find.byTooltip(tooltip)),
            matching: find.byType(IconButton),
          )
          .first,
    );

    expect(button(0, l10n.goalMilestoneMoveUp).onPressed, isNull);
    expect(button(1, l10n.goalMilestoneMoveDown).onPressed, isNull);
    await app.tap(inRow(0, find.byTooltip(l10n.goalMilestoneMoveDown)));
    expect(
      tester.getTopLeft(find.text('Two')).dy,
      lessThan(tester.getTopLeft(find.text('One')).dy),
    );

    await app.close();
  });

  testWidgets('Remove takes a milestone away', (tester) async {
    final app = await openForm(tester);

    await addMilestone(app, tester, 'One');
    await app.tap(inRow(0, find.byTooltip(l10n.goalMilestoneRemove)));
    expect(rows, findsNothing);
    expect(find.text(l10n.goalMilestonesEmpty), findsOneWidget);

    await app.close();
  });

  testWidgets('dragging by the handle reorders', (tester) async {
    final app = await openForm(tester);

    await addMilestone(app, tester, 'One');
    await addMilestone(app, tester, 'Two');
    final height = tester.getSize(rows.first).height;
    final gesture = await tester.startGesture(
      tester.getCenter(inRow(0, find.byType(ReorderableDragStartListener))),
    );
    await tester.pump();
    for (var step = 0; step < 6; step++) {
      await gesture.moveBy(Offset(0, height / 3));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Two')).dy,
      lessThan(tester.getTopLeft(find.text('One')).dy),
    );

    await app.close();
  });

  testWidgets('the summary counts milestones with a title', (tester) async {
    final app = await openForm(tester);

    await addMilestone(app, tester, 'One', isDone: true);
    await addMilestone(app, tester, 'Two');
    expect(find.text(l10n.goalMilestonesSummary(1, 2, 50)), findsOneWidget);

    await app.close();
  });
}
