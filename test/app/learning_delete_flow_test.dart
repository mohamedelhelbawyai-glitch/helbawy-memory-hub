import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_learning_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_skills_row.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/fakes.dart';
import '../support/goal_fakes.dart';
import '../support/learning_fakes.dart';
import '../support/note_fakes.dart';
import '../support/skill_fakes.dart';

const _lockTitle = 'Enter your PIN';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final undo = find.widgetWithText(TextButton, l10n.undo);
  final isolates = aLearningTopic(
    id: 1,
    title: 'Dart isolates',
    source: 'Official docs',
    whatToCover: 'SendPort and ReceivePort',
    resourceLinks: const [
      'https://dart.dev/language/concurrency',
      'https://api.dart.dev/dart-isolate',
    ],
    priority: LearningPriority.high,
    reviewOn: DateTime(2026, 12, 20),
    stage: LearningStage.learned,
    stageChangedAt: DateTime(2026, 12, 10),
    learningNotes: 'Spawning isolates keeps UI smooth.',
    linkedSkillId: 7,
    isFavorite: true,
    tags: const ['dart', 'async'],
  );

  Future<AppHarness> launch(
    WidgetTester tester, {
    String? pin,
    bool withSecondTopic = true,
  }) async {
    seedFinishedOwner(pin: pin);
    final app = AppHarness(tester);
    app.certificates.items.add(aCertificate(id: 1, title: 'Cloud cert'));
    app.notes.items.add(aNote(id: 1, title: 'Quick note'));
    app.goals.items.add(aGoal(id: 1, title: 'Alpha'));
    app.skills.items.add(aSkill(id: 7, name: 'Dart concurrency'));
    app.learningTopics.items.add(isolates);
    if (withSecondTopic) {
      app.learningTopics.items.add(
        aLearningTopic(
          id: 2,
          title: 'SQLite FTS5',
          stage: LearningStage.toLearn,
        ),
      );
    }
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

  Future<void> deleteIsolates(AppHarness app) async {
    await tap(app, find.byType(HomeLearningRow));
    await tap(app, find.text(l10n.learningStageLearned));
    await tap(app, find.text('Dart isolates'));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  Future<void> deleteSkill(AppHarness app) async {
    await tap(app, find.byType(HomeSkillsRow));
    await tap(app, find.text('Dart concurrency'));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  Future<void> deleteGoal(AppHarness app) async {
    await tap(app, find.byType(HomeGoalsRow));
    await tap(app, find.text('Alpha'));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  Future<void> deleteNote(AppHarness app) async {
    await tap(app, find.byType(HomeNotesRow));
    await tap(app, find.text('Quick note'));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  Future<void> deleteCertificate(AppHarness app) async {
    await tap(app, find.byType(HomeCertificatesRow));
    await tap(app, find.text('Cloud cert'));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  testWidgets('deleting a topic offers Undo for five seconds', (tester) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    expect(find.text('Dart isolates'), findsNothing);
    expect(find.text(l10n.deletedMessage), findsOneWidget);
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 4));
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 2));
    expect(undo, findsNothing);
    expect(app.learningTopics.deleted.keys, [1]);
    await app.close();
  });

  testWidgets(
    'tab counts and Home count drop at once while linked skill stays untouched',
    (tester) async {
      final app = await launch(tester);
      final skills = List.of(app.skills.items);
      await deleteIsolates(app);
      // Learned tab count drops to 0; To learn tab still has 1.
      expect(
        find.text(l10n.learningTabSummary(l10n.learningStageLearned, 0)),
        findsOneWidget,
      );
      await tap(app, find.byType(BackButton));
      expect(
        find.descendant(
          of: find.byType(HomeLearningRow),
          matching: find.text(l10n.itemCount(1)),
        ),
        findsOneWidget,
      );
      expect(app.skills.items, skills);
      expect(app.skills.deleted, isEmpty);
      await app.close();
    },
  );

  testWidgets('Undo restores the topic unchanged and opens its detail', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    await tap(app, undo);
    expect(app.learningTopics.deleted, isEmpty);
    expect(
      app.learningTopics.items.singleWhere((topic) => topic.id == 1),
      isolates,
    );
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    expect(find.text('Dart isolates'), findsOneWidget);
    expect(find.text('Dart concurrency'), findsOneWidget);
    expect(find.text('dart.dev/language/concurrency'), findsOneWidget);
    expect(find.text('api.dart.dev/dart-isolate'), findsOneWidget);
    expect(find.text('Spawning isolates keeps UI smooth.'), findsOneWidget);
    expect(find.text('dart'), findsOneWidget);
    expect(find.text('async'), findsOneWidget);
    expect(find.text(l10n.learningStageUpdated('10 Dec 2026')), findsOneWidget);
    await app.close();
  });

  testWidgets('a learning delete replaces a skill Undo', (tester) async {
    final app = await launch(tester);
    await deleteSkill(app);
    await tap(app, find.byType(BackButton));
    await deleteIsolates(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.learningTopics.deleted, isEmpty);
    expect(app.skills.deleted.keys, [7]);
    await app.close();
  });

  testWidgets('a skill delete replaces a learning Undo', (tester) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    await tap(app, find.byType(BackButton));
    await deleteSkill(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.skills.deleted, isEmpty);
    expect(app.learningTopics.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('a goal delete replaces a learning Undo', (tester) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    await tap(app, find.byType(BackButton));
    await deleteGoal(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.goals.deleted, isEmpty);
    expect(app.learningTopics.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('a note delete replaces a learning Undo', (tester) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    await tap(app, find.byType(BackButton));
    await deleteNote(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.notes.deleted, isEmpty);
    expect(app.learningTopics.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('a certificate delete replaces a learning Undo', (tester) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    await tap(app, find.byType(BackButton));
    await deleteCertificate(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.certificates.deleted, isEmpty);
    expect(app.learningTopics.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('a learning delete replaces a certificate Undo', (tester) async {
    final app = await launch(tester);
    await deleteCertificate(app);
    await tap(app, find.byType(BackButton));
    await deleteIsolates(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.learningTopics.deleted, isEmpty);
    expect(app.certificates.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('time runs while locked, and the lock screen stays bare', (
    tester,
  ) async {
    final app = await launch(tester, pin: '1234');
    await deleteIsolates(app);
    await app.background(const Duration(minutes: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await app.enterPin('1234');
    expect(undo, findsNothing);
    expect(app.learningTopics.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('Undo returns after unlocking with time left', (tester) async {
    seedFinishedOwner(pin: '1234', lockAfterMinutes: 0);
    final app = AppHarness(tester);
    app.learningTopics.items.add(isolates);
    await app.launch();
    await app.enterPin('1234');
    await deleteIsolates(app);
    await app.background(const Duration(seconds: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    for (final digit in '1234'.split('')) {
      await tap(app, find.byKey(ValueKey('pin-key-$digit')));
    }
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('a failed delete says so and keeps the topic', (tester) async {
    final app = await launch(tester);
    app.learningTopics.deleteFailure = FailureKind.saveFailed;
    await deleteIsolates(app);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.text('Dart isolates'), findsOneWidget);
    expect(app.learningTopics.deleted, isEmpty);
    await app.close();
  });

  testWidgets('a failed Undo says so and offers it again', (tester) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    app.learningTopics.restoreFailure = FailureKind.saveFailed;
    await tap(app, undo);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('Reset during Undo erases learning topics and the offer', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteIsolates(app);
    app.learningTopics
      ..isUnreadable = true
      ..notifyChanged();
    await app.pumpFrames();
    expect(find.byType(StoredDataError), findsOneWidget);
    await tap(app, find.text(l10n.resetApp));
    await tap(app, find.text(l10n.resetConfirm));
    expect(app.learningTopics.items, isEmpty);
    expect(app.learningTopics.deleted, isEmpty);
    expect(app.learningTopics.linkedSkills, isEmpty);
    expect(undo, findsNothing);
    await app.close();
  });

  testWidgets('deleting the last topic shows the empty state with Undo', (
    tester,
  ) async {
    final app = await launch(tester, withSecondTopic: false);
    await deleteIsolates(app);
    expect(find.text(l10n.learningEmptyTitle), findsOneWidget);
    expect(undo, findsOneWidget);
    await app.close();
  });
}
