import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/goal_fakes.dart';
import '../support/note_fakes.dart';

const _lockTitle = 'Enter your PIN';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final undo = find.widgetWithText(TextButton, l10n.undo);
  final line = find.byKey(const ValueKey('undo-line'));
  final alpha = aGoal(
    id: 1,
    title: 'Alpha',
    whyItMatters: 'Focus',
    tags: const ['books'],
    isFavorite: true,
    targetDate: DateTime(2026, 12, 20),
    milestones: const [
      GoalMilestone(id: 11, title: 'One', isDone: true),
      GoalMilestone(id: 12, title: 'Two', isDone: false),
    ],
    progress: 50,
    updatedAt: DateTime(2026, 12, 3),
  );

  Future<AppHarness> launch(
    WidgetTester tester, {
    String? pin,
    bool withBeta = true,
  }) async {
    seedFinishedOwner(pin: pin);
    final app = AppHarness(tester);
    app.goals.items.add(alpha);
    if (withBeta) {
      app.goals.items.add(
        aGoal(id: 2, title: 'Beta', updatedAt: DateTime(2026, 12, 2)),
      );
    }
    app.notes.items.add(aNote(id: 1, title: 'Memo'));
    await app.launch();
    if (pin != null) await app.enterPin(pin);
    return app;
  }

  /// The running-out line never lets the tree settle before it ends.
  Future<void> frames(AppHarness app) async {
    for (var frame = 0; frame < 6; frame++) {
      await app.tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(AppHarness app, Finder finder) async {
    await app.tester.ensureVisible(finder);
    await app.tester.pump();
    await app.tester.tap(finder);
    await frames(app);
  }

  Future<void> pass(AppHarness app, Duration duration) async {
    app.clock.advance(duration);
    await app.tester.pump(duration);
    await frames(app);
  }

  Future<void> deleteAlpha(AppHarness app) async {
    await app.tap(find.byType(HomeGoalsRow));
    await app.tap(find.text('Alpha'));
    await app.tap(find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  Future<void> deleteMemo(AppHarness app) async {
    await tap(app, find.byType(HomeNotesRow));
    await tap(app, find.text('Memo'));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  testWidgets('deleting a goal offers Undo for five seconds', (tester) async {
    final app = await launch(tester);
    await deleteAlpha(app);
    expect(find.text('Alpha'), findsNothing);
    expect(find.text(l10n.deletedMessage), findsOneWidget);
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 4));
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 2));
    expect(undo, findsNothing);
    expect(app.goals.deleted.keys, [1]);
    await app.close();
  });

  for (final language in ['en', 'ar']) {
    testWidgets('the line runs out toward the start: $language', (
      tester,
    ) async {
      final words = lookupAppLocalizations(Locale(language));
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final app = await launch(tester);
      await app.tap(find.byType(HomeGoalsRow));
      await app.tap(find.text('Alpha'));
      await app.tap(find.byTooltip(words.deleteAction));
      await tap(app, find.text(words.deleteConfirm));

      final before = tester.getRect(line);
      await tester.pump(const Duration(seconds: 1));
      final after = tester.getRect(line);

      expect(after.width, lessThan(before.width));
      if (language == 'ar') {
        expect(after.right, before.right);
      } else {
        expect(after.left, before.left);
      }
      await app.close();
    });
  }

  testWidgets('Undo brings the goal back unchanged and opens it', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteAlpha(app);
    await tap(app, undo);
    expect(app.goals.deleted, isEmpty);
    expect(app.goals.items.singleWhere((goal) => goal.id == 1), alpha);
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    await app.close();
  });

  testWidgets('Home counts only goals that are not deleted', (tester) async {
    final app = await launch(tester);
    await deleteAlpha(app);
    await tap(app, find.byType(BackButton));
    expect(
      find.descendant(
        of: find.byType(HomeGoalsRow),
        matching: find.text(l10n.itemCount(1)),
      ),
      findsOneWidget,
    );
    await app.close();
  });

  testWidgets('a goal delete replaces a note Undo', (tester) async {
    final app = await launch(tester);
    await deleteMemo(app);
    await tap(app, find.byType(BackButton));
    await deleteAlpha(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.goals.deleted, isEmpty);
    expect(app.notes.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('a note delete replaces a goal Undo', (tester) async {
    final app = await launch(tester);
    await deleteAlpha(app);
    await tap(app, find.byType(BackButton));
    await deleteMemo(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.notes.deleted, isEmpty);
    expect(app.goals.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('time runs while locked, and the lock screen stays bare', (
    tester,
  ) async {
    final app = await launch(tester, pin: '1234');
    await deleteAlpha(app);
    await app.background(const Duration(minutes: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await app.enterPin('1234');
    expect(undo, findsNothing);
    expect(app.goals.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('Undo returns after unlocking with time left', (tester) async {
    seedFinishedOwner(pin: '1234', lockAfterMinutes: 0);
    final app = AppHarness(tester);
    app.goals.items.add(alpha);
    await app.launch();
    await app.enterPin('1234');
    await deleteAlpha(app);
    await app.background(const Duration(seconds: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    for (final digit in '1234'.split('')) {
      await tap(app, find.byKey(ValueKey('pin-key-$digit')));
    }
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('a failed delete says so and keeps the goal', (tester) async {
    final app = await launch(tester);
    app.goals.deleteFailure = FailureKind.saveFailed;
    await deleteAlpha(app);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(app.goals.deleted, isEmpty);
    await app.close();
  });

  testWidgets('a failed Undo says so and offers it again', (tester) async {
    final app = await launch(tester);
    await deleteAlpha(app);
    app.goals.restoreFailure = FailureKind.saveFailed;
    await tap(app, undo);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets(
    'Reset from a read error during Undo erases every goal and the offer',
    (tester) async {
      final app = await launch(tester);
      await deleteAlpha(app);
      app.goals
        ..isUnreadable = true
        ..notifyChanged();
      await app.pumpFrames();
      expect(find.byType(StoredDataError), findsOneWidget);
      await tap(app, find.text(l10n.resetApp));
      await tap(app, find.text(l10n.resetConfirm));
      expect(app.goals.items, isEmpty);
      expect(app.goals.deleted, isEmpty);
      expect(undo, findsNothing);
      await app.close();
    },
  );

  testWidgets('deleting the last goal shows the empty state with Undo', (
    tester,
  ) async {
    final app = await launch(tester, withBeta: false);
    await deleteAlpha(app);
    expect(find.text(l10n.goalsEmptyTitle), findsOneWidget);
    expect(undo, findsOneWidget);
    await app.close();
  });
}
