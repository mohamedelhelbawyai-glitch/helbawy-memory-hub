import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_learning_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_skills_row.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/goal_overview/presentation/widgets/goal_summary_row.dart';
import 'package:my_hub/shared/widgets/shimmer_container.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../support/app_harness.dart';
import '../../support/certificate_fakes.dart';
import '../../support/fakes.dart';
import '../../support/goal_fakes.dart';
import '../../support/learning_fakes.dart';
import '../../support/note_fakes.dart';
import '../../support/skill_fakes.dart';

void main() {
  for (final language in ['en', 'ar']) {
    final l10n = lookupAppLocalizations(Locale(language));

    Future<AppHarness> launch(
      WidgetTester tester, {
      int certificates = 0,
      int notes = 0,
      int skills = 0,
      int goals = 0,
      int learning = 0,
    }) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      seedFinishedOwner();
      final app = AppHarness(tester);
      app.certificates.items.addAll([
        for (var id = 1; id <= certificates; id++) aCertificate(id: id),
      ]);
      app.notes.items.addAll([
        for (var id = 1; id <= notes; id++) aNote(id: id),
      ]);
      app.skills.items.addAll([
        for (var id = 1; id <= skills; id++) aSkill(id: id),
      ]);
      app.goals.items.addAll([
        for (var id = 1; id <= goals; id++) aGoal(id: id),
      ]);
      app.learningTopics.items.addAll([
        for (var id = 1; id <= learning; id++) aLearningTopic(id: id),
      ]);
      await app.launch();
      return app;
    }

    for (final (count, text) in [
      (0, {'en': 'No items yet', 'ar': 'لا عناصر'}),
      (1, {'en': '1 item', 'ar': 'عنصر واحد'}),
      (2, {'en': '2 items', 'ar': 'عنصران'}),
      (3, {'en': '3 items', 'ar': '3 عناصر'}),
      (11, {'en': '11 items', 'ar': '11 عنصرًا'}),
    ]) {
      testWidgets('the rows count $count ($language)', (tester) async {
        final app = await launch(
          tester,
          certificates: count,
          notes: count,
          skills: count,
          goals: count,
          learning: count,
        );

        expect(find.text(l10n.certTitle), findsOneWidget);
        expect(find.text(l10n.notesTitle), findsOneWidget);
        expect(find.text(l10n.skillsTitle), findsOneWidget);
        expect(find.text(l10n.goalsTitle), findsOneWidget);
        expect(find.text(l10n.learningTitle), findsOneWidget);
        expect(find.text(text[language]!), findsNWidgets(5));
        expect(
          find.text(l10n.homeEmptyTitle),
          count == 0 ? findsOneWidget : findsNothing,
        );
        expect(find.text(l10n.tagline), findsOneWidget);
        await app.close();
      });
    }

    testWidgets(
      'the empty state sits above Certificates, Notes, Skills, Goals, To learn ($language)',
      (tester) async {
        final app = await launch(tester);

        expect(
          tester.getBottomLeft(find.text(l10n.homeEmptyBody)).dy,
          lessThan(tester.getTopLeft(find.byType(HomeCertificatesRow)).dy),
        );
        expect(
          tester.getBottomLeft(find.byType(HomeCertificatesRow)).dy,
          lessThan(tester.getTopLeft(find.byType(HomeNotesRow)).dy),
        );
        expect(
          tester.getBottomLeft(find.byType(HomeNotesRow)).dy,
          lessThan(tester.getTopLeft(find.byType(HomeSkillsRow)).dy),
        );
        expect(
          tester.getBottomLeft(find.byType(HomeSkillsRow)).dy,
          lessThan(tester.getTopLeft(find.byType(HomeGoalsRow)).dy),
        );
        expect(
          tester.getBottomLeft(find.byType(HomeGoalsRow)).dy,
          lessThan(tester.getTopLeft(find.byType(HomeLearningRow)).dy),
        );
        for (final row in [
          HomeCertificatesRow,
          HomeNotesRow,
          HomeSkillsRow,
          HomeGoalsRow,
          HomeLearningRow,
        ]) {
          final chevron = tester.widget<SvgPicture>(
            find
                .descendant(
                  of: find.byType(row),
                  matching: find.byType(SvgPicture),
                )
                .last,
          );
          expect(chevron.matchTextDirection, isTrue);
        }
        await app.close();
      },
    );
  }

  testWidgets('hides Nothing here yet when only Notes has items', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..notes.items.add(aNote());
    await app.launch();

    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('No items yet'), findsNWidgets(4));
    expect(find.text('1 item'), findsOneWidget);
    await app.close();
  });

  testWidgets('hides Nothing here yet when only Certificates has items', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..certificates.items.add(aCertificate());
    await app.launch();

    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('No items yet'), findsNWidgets(4));
    await app.close();
  });

  testWidgets('hides Nothing here yet when only Goals has items', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..goals.items.add(aGoal());
    await app.launch();

    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('No items yet'), findsNWidgets(4));
    await app.close();
  });

  testWidgets('hides Nothing here yet when only Skills has items', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..skills.items.add(aSkill());
    await app.launch();

    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('No items yet'), findsNWidgets(4));
    await app.close();
  });

  testWidgets('hides Nothing here yet when only To learn has items', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..learningTopics.items.add(aLearningTopic());
    await app.launch();

    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('No items yet'), findsNWidgets(4));
    await app.close();
  });

  testWidgets('keeps Lock now above the areas', (tester) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');

    expect(find.byTooltip('Lock now'), findsOneWidget);
    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.byType(HomeSkillsRow), findsOneWidget);
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    expect(find.byType(HomeLearningRow), findsOneWidget);
    await app.close();
  });

  testWidgets('shows placeholders while any count is read', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    final holdCerts = app.certificates.holdReads = Completer<void>();
    final holdNotes = app.notes.holdReads = Completer<void>();
    final holdSkills = app.skills.holdReads = Completer<void>();
    final holdGoals = app.goals.holdReads = Completer<void>();
    final holdLearning = app.learningTopics.holdReads = Completer<void>();
    // A shimmer never settles, so the frames are pumped by hand.
    await app.launchWithoutSettling();

    expect(find.byType(ShimmerContainer), findsNWidgets(5));
    expect(find.byType(HomeCertificatesRow), findsNothing);
    expect(find.byType(HomeNotesRow), findsNothing);
    expect(find.byType(HomeGoalsRow), findsNothing);
    expect(find.byType(HomeLearningRow), findsNothing);

    holdCerts.complete();
    await app.pumpFrames();
    expect(find.byType(ShimmerContainer), findsNWidgets(5));
    expect(find.byType(HomeNotesRow), findsNothing);
    expect(find.byType(HomeGoalsRow), findsNothing);

    holdNotes.complete();
    await app.pumpFrames();
    expect(find.byType(ShimmerContainer), findsNWidgets(5));
    expect(find.byType(HomeGoalsRow), findsNothing);

    holdSkills.complete();
    await app.pumpFrames();
    expect(find.byType(ShimmerContainer), findsNWidgets(5));
    expect(find.byType(HomeSkillsRow), findsNothing);

    holdGoals.complete();
    await app.pumpFrames();
    expect(find.byType(ShimmerContainer), findsNWidgets(5));
    expect(find.byType(HomeLearningRow), findsNothing);

    holdLearning.complete();
    await tester.pumpAndSettle();
    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.byType(HomeSkillsRow), findsOneWidget);
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    expect(find.byType(HomeLearningRow), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable certificate count offers one retry and reset', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..certificates.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text('Nothing here yet'), findsNothing);
    app.certificates.isUnreadable = false;
    await app.tapText('Try again');

    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable notes count offers one retry and reset', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..notes.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text('Nothing here yet'), findsNothing);
    app.notes.isUnreadable = false;
    await app.tapText('Try again');

    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable goals count offers one retry and reset', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..goals.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text('Nothing here yet'), findsNothing);
    app.goals.isUnreadable = false;
    await app.tapText('Try again');

    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable skills count offers one retry and reset', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..skills.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text('Nothing here yet'), findsNothing);
    app.skills.isUnreadable = false;
    await app.tapText('Try again');

    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.byType(HomeSkillsRow), findsOneWidget);
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    expect(find.byType(HomeLearningRow), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable learning count offers one retry and reset', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..learningTopics.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text('Nothing here yet'), findsNothing);
    app.learningTopics.isUnreadable = false;
    await app.tapText('Try again');

    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.byType(HomeSkillsRow), findsOneWidget);
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    expect(find.byType(HomeLearningRow), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping To learn opens /learning on To learn tab', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.learningTopics.items.addAll([
      aLearningTopic(id: 1, title: 'Dart isolates'),
      aLearningTopic(id: 2, title: 'Done topic', stage: LearningStage.learned),
    ]);
    await app.launch();

    expect(find.text('2 items'), findsOneWidget);
    await app.tap(find.byType(HomeLearningRow));
    expect(find.textContaining('ls learning/'), findsOneWidget);
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
    expect(find.text('Dart isolates'), findsOneWidget);
    expect(find.text('Done topic'), findsNothing);
    await app.close();
  });

  testWidgets('tapping Skills opens /skills', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();

    await app.tap(find.byType(HomeSkillsRow));

    expect(find.text(r'$ ls skills/'), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping Notes opens /notes', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();

    await app.tap(find.byType(HomeNotesRow));

    expect(find.text(r'$ ls notes/'), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping Goals opens /goals on In progress', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.goals.items.addAll([
      aGoal(title: 'Run A'),
      aGoal(id: 2, title: 'Plan A', status: GoalStatus.planned),
    ]);
    await app.launch();

    expect(find.text('2 items'), findsOneWidget);
    await app.tap(find.byType(HomeGoalsRow));
    expect(find.textContaining('ls goals/'), findsOneWidget);
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
    expect(find.text('Run A'), findsOneWidget);
    expect(find.text('Plan A'), findsNothing);
    await app.close();
  });

  testWidgets('Goals in progress is hidden without goals in progress', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)
      ..goals.items.addAll([
        aGoal(id: 1, status: GoalStatus.planned),
        aGoal(id: 2, status: GoalStatus.done),
      ]);
    await app.launch();

    expect(find.text('// Goals in progress'), findsNothing);
    expect(find.byType(GoalSummaryRow), findsNothing);
    await app.close();
  });

  testWidgets('Goals in progress shows two goals below the rows', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)
      ..goals.items.addAll([
        aGoal(id: 1, title: 'Run A'),
        aGoal(id: 2, title: 'Run B'),
      ]);
    await app.launch();

    expect(find.text('// Goals in progress'), findsOneWidget);
    expect(find.byType(GoalSummaryRow), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('// Goals in progress')).dy,
      greaterThan(tester.getBottomLeft(find.byType(HomeGoalsRow)).dy),
    );
    await app.close();
  });

  testWidgets(
    'Goals in progress shows the three most recently updated of five',
    (tester) async {
      seedFinishedOwner();
      final app = AppHarness(tester)
        ..goals.items.addAll([
          for (var day = 1; day <= 5; day++)
            aGoal(
              id: day,
              title: 'Goal $day',
              updatedAt: DateTime(2026, 12, day),
            ),
        ]);
      await app.launch();

      expect(find.byType(GoalSummaryRow), findsNWidgets(3));
      expect(find.text('Goal 5'), findsOneWidget);
      expect(find.text('Goal 4'), findsOneWidget);
      expect(find.text('Goal 3'), findsOneWidget);
      expect(find.text('Goal 2'), findsNothing);
      expect(find.text('Goal 1'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Goal 5')).dy,
        lessThan(tester.getTopLeft(find.text('Goal 4')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Goal 4')).dy,
        lessThan(tester.getTopLeft(find.text('Goal 3')).dy),
      );
      await app.close();
    },
  );

  testWidgets('a goal in progress looks like its list row', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester)
      ..goals.items.add(
        aGoal(
          title: 'Run A',
          progress: 40,
          tags: const ['health', 'daily', 'run'],
        ),
      );
    await app.launch();

    final row = find.byType(GoalSummaryRow);
    expect(
      find.descendant(of: row, matching: find.text('40%')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('In progress')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('health')),
      findsOneWidget,
    );
    expect(find.descendant(of: row, matching: find.text('+1')), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.byTooltip('Add to favorites')),
      findsOneWidget,
    );
    await app.close();
  });

  testWidgets('tapping a goal in progress opens it and Back returns to Home', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..goals.items.add(aGoal(title: 'Run A'));
    await app.launch();

    await app.tapText('Run A');
    expect(find.byTooltip('Edit this item'), findsOneWidget);
    await app.tap(find.byType(BackButton));
    expect(find.byType(HomeGoalsRow), findsOneWidget);
    expect(find.text('Run A'), findsOneWidget);
    await app.close();
  });

  testWidgets('the star on Home is stored and keeps the order', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester)
      ..goals.items.addAll([
        aGoal(id: 1, title: 'Run A', updatedAt: DateTime(2026, 12, 2)),
        aGoal(id: 2, title: 'Run B', updatedAt: DateTime(2026, 12, 3)),
      ]);
    await app.launch();

    await app.tap(find.byTooltip('Add to favorites').last);
    expect(
      app.goals.items.firstWhere((goal) => goal.id == 1).isFavorite,
      isTrue,
    );
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Run B')).dy,
      lessThan(tester.getTopLeft(find.text('Run A')).dy),
    );
    await app.close();
  });

  testWidgets('a failed star on Home says so and goes back', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..goals.items.add(aGoal(title: 'Run A'));
    app.goals.favoriteFailure = FailureKind.saveFailed;
    await app.launch();

    await app.tap(find.byTooltip('Add to favorites'));
    expect(find.text('Could not save. Try again.'), findsOneWidget);
    expect(find.byTooltip('Add to favorites'), findsOneWidget);
    expect(find.byTooltip('Remove from favorites'), findsNothing);
    await app.close();
  });

  testWidgets('Try again also reads the goals in progress again', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..goals.items.add(aGoal(title: 'Run A'));
    app.goals.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.byType(GoalSummaryRow), findsNothing);
    app.goals.isUnreadable = false;
    await app.tapText('Try again');
    expect(find.byType(GoalSummaryRow), findsOneWidget);
    expect(find.text('Run A'), findsOneWidget);
    await app.close();
  });
}
