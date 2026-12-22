import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_file_preview.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
import 'package:my_hub/features/goals/presentation/bloc/goal_form_bloc.dart';
import 'package:my_hub/features/goals/presentation/widgets/goal_milestone_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_learning_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_skills_row.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_form_bloc.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_resource_link_row.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_stage_picker.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_stage_section.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_form_bloc.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/certificate_form.dart';
import '../support/fakes.dart';
import '../support/goal_fakes.dart';
import '../support/learning_fakes.dart';
import '../support/note_fakes.dart';
import '../support/skill_fakes.dart';

/// Walks every screen on a small phone with large text. A clipped or
/// overflowing layout fails the test.
void main() {
  for (final language in ['en', 'ar']) {
    for (final brightness in Brightness.values) {
      for (final textScale in [1.0, 2.0]) {
        final name = '$language ${brightness.name} text x$textScale';

        void useDevice(WidgetTester tester) {
          tester.view.physicalSize = const Size(320, 568);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher
            ..localesTestValue = [Locale(language)]
            ..platformBrightnessTestValue = brightness
            ..textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
        }

        final l10n = lookupAppLocalizations(Locale(language));

        Finder goalTab(String text) =>
            find.descendant(of: find.byType(Tab), matching: find.text(text));

        testWidgets('welcome and PIN setup fit: $name', (tester) async {
          useDevice(tester);
          emptyStorage();
          final app = AppHarness(tester);
          await app.launch();
          await app.tapText(l10n.next);
          await app.tapText(l10n.next);
          await app.tapText(l10n.appLock);
          await app.enterPin('1234');
          await app.enterPin('4321');
          expect(find.text(l10n.pinMismatch), findsOneWidget);
          await app.enterPin('1234');
          await app.enterPin('1234');
          await app.tapText(l10n.wStart);
          expect(find.text(l10n.homeEmptyTitle), findsOneWidget);
          await app.close();
        });

        testWidgets('lock, home, settings and dialogs fit: $name', (
          tester,
        ) async {
          useDevice(tester);
          seedFinishedOwner(pin: '1234', biometric: true);
          final app = AppHarness(tester);
          await app.launch();
          for (var attempt = 0; attempt < 5; attempt++) {
            await app.enterPin('0000');
          }
          await app.tapText(l10n.forgotPin);
          await app.tapText(l10n.cancel);
          await app.wait(const Duration(seconds: 30));
          await app.enterPin('1234');
          await app.tapText(l10n.tabSettings);
          await app.tapText(l10n.lockAfter);
          await app.tapText(l10n.lockAfter15);
          await app.dismissSnackBar();
          await app.tapText(l10n.changePin);
          await app.tapText(l10n.cancel);
          final direction = Directionality.of(
            tester.element(find.text(l10n.changePin)),
          );
          expect(
            direction,
            language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          await app.close();
        });

        testWidgets('certificate screens fit: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.certificates.items.add(
            aCertificate(
              title: 'A very long certificate title ' * 3,
              issuer: 'An issuer with a very long name ' * 2,
              expiryDate: DateTime(2026, 12, 20),
              credentialId: 'ABC-123456789-XYZ-000000000000',
              link: 'https://verify.example.com/a/very/long/address/indeed',
              description: 'What it covers, when to renew. ' * 4,
              tags: ['a rather long tag name here', 'cloud', 'three', 'four'],
              file: aFile(name: 'a-very-long-file-name-for-a-proof-file.jpg'),
            ),
          );
          await app.launch();
          await app.tap(find.byType(HomeCertificatesRow));
          await app.tapText(l10n.certAdd);
          await app.tapText(l10n.save);
          final form = CertificateForm(app);
          await form.addTag('a rather long tag name that goes on');
          await form.attachFile(l10n);
          await app.tap(find.text(l10n.fileReplace));
          await app.tap(find.text(l10n.cancel).last);
          app.certificates.createFailure = FailureKind.storageFull;
          await form.fillRequired();
          await app.tapText(l10n.save);
          expect(find.text(l10n.storageFullBody), findsOneWidget);
          await app.tapText(l10n.cancel);
          await app.tapText(l10n.discard);
          await app.tap(find.byType(CertificateRow));
          await app.tap(find.byType(CertificateFilePreview));
          await app.tap(find.byTooltip(l10n.viewerClose));
          expect(find.text(l10n.fileShare), findsOneWidget);
          await app.tap(find.byTooltip(l10n.editAction));
          expect(find.text(l10n.certEditTitle), findsOneWidget);
          await app.tapText(l10n.saveChanges);
          await app.dismissSnackBar();
          await app.tap(find.byTooltip(l10n.deleteAction));
          expect(find.text(l10n.deleteBody), findsOneWidget);
          await app.tapText(l10n.cancel);
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(CertificateRow),
            Offset(language == 'ar' ? 200 : -200, 0),
          );
          await tester.pumpAndSettle();
          await app.tap(find.text(l10n.swipeDelete));
          await tester.ensureVisible(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          await tester.tap(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          expect(find.text(l10n.undo), findsOneWidget);
          await app.close();
        });

        testWidgets('notes screens fit: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.notes.items.addAll([
            aNote(
              id: 1,
              title: 'A very long note title that keeps going ' * 3,
              body: '# A heading\n**bold** and *italic* ' * 6,
              tags: ['a rather long tag name here', 'cloud', 'three', 'four'],
              isFavorite: true,
            ),
            aNote(id: 2, title: 'Second', body: '- one\n- two\n1. three'),
          ]);
          app.noteDrafts.drafts[NoteDraft.newDraftKey] = NoteDraft(
            title: 'A draft title ' * 4,
          );
          await app.launch();
          await app.tap(find.byType(HomeNotesRow));
          expect(find.text(l10n.noteDraftTitle), findsOneWidget);

          await tester.ensureVisible(find.text('Second'));
          await tester.pumpAndSettle();
          await tester.longPress(find.text('Second'));
          await tester.pumpAndSettle();
          expect(find.text(l10n.notesSelectedCount(1)), findsOneWidget);
          await app.tap(find.byTooltip(l10n.deleteAction));
          expect(find.text(l10n.notesDeleteManyTitle(1)), findsOneWidget);
          await app.tapText(l10n.cancel);
          await app.tap(find.byTooltip(l10n.notesExitSelection));

          await tester.ensureVisible(find.byType(NoteRow).last);
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(NoteRow).last,
            Offset(language == 'ar' ? 200 : -200, 0),
          );
          await tester.pumpAndSettle();
          expect(find.text(l10n.swipeDelete), findsOneWidget);
          await tester.ensureVisible(find.text(l10n.noteDraftContinue));
          await tester.pumpAndSettle();
          await app.tapText(l10n.noteDraftContinue);
          expect(find.text(l10n.notesNewTitle), findsOneWidget);
          await app.tap(find.byTooltip(l10n.noteFormatLink));
          expect(find.text(l10n.noteLinkDialogTitle), findsOneWidget);
          await app.tapText(l10n.noteLinkInsert);
          expect(find.text(l10n.badLink), findsOneWidget);
          await app.tap(find.text(l10n.cancel).last);
          await app.tapText(l10n.notesModePreview);
          await app.tapText(l10n.notesModeWrite);
          app.notes.createFailure = FailureKind.storageFull;
          await app.tapText(l10n.save);
          expect(find.text(l10n.storageFullBody), findsOneWidget);
          app.notes.createFailure = null;
          await app.tapText(l10n.cancel);
          await app.tapText(l10n.discard);

          await app.tap(find.textContaining('A very long note title'));
          expect(find.byTooltip(l10n.editAction), findsOneWidget);
          expect(find.byType(RichText), findsWidgets);
          await app.tap(find.byTooltip(l10n.editAction));
          expect(find.text(l10n.notesEditTitle), findsOneWidget);
          await app.tapText(l10n.saveChanges);
          await app.dismissSnackBar();
          await app.tap(find.byTooltip(l10n.deleteAction));
          expect(find.text(l10n.deleteBody), findsOneWidget);
          await app.tapText(l10n.cancel);
          await app.close();
        });

        testWidgets('goals screens fit: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.goals.items.addAll([
            aGoal(
              id: 1,
              title: 'A very long goal title that keeps going ' * 3,
              area: 'An area with a rather long name ' * 2,
              targetDate: DateTime(2026, 12, 20),
              progress: 50,
              isFavorite: true,
              whyItMatters: 'Because it matters a lot to me. ' * 4,
              tags: const [
                'a rather long tag name here',
                'cloud',
                'three',
                'four',
              ],
              milestones: [
                GoalMilestone(
                  id: 1,
                  title: 'A long milestone title that wraps over lines ' * 2,
                  isDone: true,
                ),
                const GoalMilestone(id: 2, title: 'Second step', isDone: false),
              ],
            ),
            aGoal(
              id: 2,
              title: 'Planned and late',
              status: GoalStatus.planned,
              targetDate: DateTime(2026, 11, 1),
              progress: 0,
            ),
            aGoal(
              id: 3,
              title: 'Done one',
              status: GoalStatus.done,
              progress: 100,
            ),
          ]);
          await app.launch();
          expect(find.text('// ${l10n.goalsInProgressTitle}'), findsOneWidget);
          await app.tap(find.byType(HomeGoalsRow));
          await app.tap(find.textContaining(l10n.listFilterSort));
          await app.tapText(l10n.fieldTargetDate);
          await app.tapText('#cloud');
          await app.tapText(l10n.listFavoritesOnly);
          await app.tapText(l10n.listShowCount(1));
          expect(find.text(l10n.listFilterSortCount(3)), findsOneWidget);
          await app.tap(find.widgetWithText(TextButton, l10n.listClearAll));
          await tester.enterText(find.byType(TextField), 'zzz');
          await tester.pumpAndSettle();
          expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);
          await app.tap(find.widgetWithText(OutlinedButton, l10n.listClearAll));
          await app.tap(goalTab(l10n.goalStatusAbandoned));
          expect(
            find.text(l10n.goalsTabSummary(l10n.goalStatusAbandoned, 0)),
            findsOneWidget,
          );
          await app.tap(goalTab(l10n.goalStatusDone));
          await app.tapText('Done one');
          expect(find.text(l10n.goalReached), findsOneWidget);
          await app.tap(find.byType(BackButton));
          await app.tap(goalTab(l10n.goalStatusPlanned));
          await app.tapText('Planned and late');
          await app.tap(find.byTooltip(l10n.editAction));
          expect(find.byType(Slider), findsOneWidget);
          expect(find.text(l10n.goalProgressHelp), findsOneWidget);
          await app.tapText(l10n.cancel);
          await app.tap(find.byType(BackButton));
          await app.tap(goalTab(l10n.goalStatusInProgress));
          await app.tap(find.textContaining('A very long goal title'));
          expect(find.text('Second step'), findsOneWidget);
          expect(
            find.textContaining(language == 'ar' ? 'ديسمبر 2026' : 'Dec 2026'),
            findsWidgets,
          );
          expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);
          await app.tap(find.byTooltip(l10n.editAction));
          expect(find.text(l10n.goalsEditTitle), findsOneWidget);
          for (var step = 0; step < 4; step++) {
            await app.tapText(l10n.goalMilestoneAdd);
          }
          await app.tap(
            find.widgetWithText(ChoiceChip, l10n.goalStatusAbandoned),
          );
          await app.tapText(l10n.saveChanges);
          expect(find.text(l10n.goalSetAside), findsOneWidget);
          await app.dismissSnackBar();
          await app.tap(find.byTooltip(l10n.deleteAction));
          expect(find.text(l10n.deleteBody), findsOneWidget);
          await tester.ensureVisible(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          await tester.tap(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          expect(find.text(l10n.undo), findsOneWidget);
          await app.dismissSnackBar();
          await app.tapText(l10n.goalsAdd);
          expect(find.text(l10n.goalsNewTitle), findsOneWidget);
          await tester.enterText(
            find.descendant(
              of: find.byKey(const ValueKey(GoalTextField.title)),
              matching: find.byType(TextField),
            ),
            'New goal',
          );
          await tester.pump();
          await app.tapText(l10n.datePick);
          await tester.tap(
            find.descendant(of: find.byType(Dialog), matching: find.text('4')),
          );
          await app.tap(
            find.text(
              MaterialLocalizations.of(tester.element(find.byType(Dialog)))
                  .okButtonLabel,
            ),
          );
          await app.tapText(l10n.goalMilestoneAdd);
          await tester.enterText(
            find.descendant(
              of: find.byType(GoalMilestoneRow),
              matching: find.byType(TextField),
            ),
            'Step',
          );
          await tester.pump();
          await app.tap(
            find.descendant(
              of: find.byType(GoalMilestoneRow),
              matching: find.byType(Checkbox),
            ),
          );
          await app.tapText(l10n.save);
          expect(find.text(l10n.goalPastDateTitle), findsOneWidget);
          await app.tapText(l10n.goalPastDateSave);
          expect(find.text(l10n.goalDoneQuestionTitle), findsOneWidget);
          await app.tapText(l10n.goalNotNow);
          await app.close();
        });

        testWidgets('skills screens fit: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.certificates.items.add(
            aCertificate(
              id: 7,
              title: 'A certificate with a long title ' * 2,
              issuer: 'An issuer with a long name',
            ),
          );
          app.skills.items.addAll([
            aSkill(
              name: 'A very long skill name that keeps on going ' * 3,
              category: 'A category with a rather long name ' * 2,
              level: SkillLevel.advanced,
              yearsOfExperience: 11,
              lastUsed: DateTime(2026, 11, 2),
              notes: 'Practised every day for a long while. ' * 4,
              tags: const ['a rather long tag name here', 'mobile', 'three'],
              isFavorite: true,
            ),
            aSkill(id: 2, name: 'Figma', category: null, yearsOfExperience: 1),
          ]);
          app.skills.links[1] = [
            aCertificateReference(
              id: 7,
              title: 'A certificate with a long title ' * 2,
              issuer: 'An issuer with a long name',
            ),
          ];
          await app.launch();
          expect(find.byType(HomeSkillsRow), findsOneWidget);
          await app.tap(find.byType(HomeSkillsRow));
          expect(find.text('// ${l10n.skillNoCategory}'), findsOneWidget);
          expect(find.text(l10n.skillYears(11)), findsOneWidget);
          await app.tap(find.textContaining(l10n.listFilterSort));
          expect(find.text('#mobile'), findsOneWidget);
          await app.tapText(l10n.skillLevelBeginner);
          await app.tapText(l10n.fieldLastUsed);
          await app.tapText(l10n.listShowCount(0));
          expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);
          expect(find.byType(InputChip), findsNWidgets(2));
          await app.tap(find.widgetWithText(OutlinedButton, l10n.listClearAll));
          await app.tap(find.textContaining('A very long skill name'));
          expect(find.text(l10n.skillLevelAdvanced), findsOneWidget);
          expect(
            find.textContaining(language == 'ar' ? 'نوفمبر 2026' : 'Nov 2026'),
            findsWidgets,
          );
          expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);
          await app.tap(find.byTooltip(l10n.editAction));
          expect(find.text(l10n.skillsEditTitle), findsOneWidget);
          for (final tag in ['five', 'six', 'seven', 'eight', 'nine']) {
            await tester.enterText(
              find.descendant(
                of: find.byType(TagEditor),
                matching: find.byType(TextField),
              ),
              tag,
            );
            await tester.pump();
            await app.tapText(l10n.tagAdd);
          }
          await app.tapText(l10n.skillYearsMore);
          await app.tapText(l10n.skillLinkCertificate);
          expect(find.text(l10n.skillLinkSheetTitle), findsOneWidget);
          await app.tapText(l10n.skillLinkDone);
          await tester.enterText(
            find.descendant(
              of: find.byKey(const ValueKey(SkillTextField.name)),
              matching: find.byType(TextField),
            ),
            'Figma',
          );
          await tester.pump();
          await app.tapText(l10n.saveChanges);
          expect(find.text(l10n.skillDuplicateTitle), findsOneWidget);
          await app.tapText(l10n.skillSaveAnyway);
          await app.dismissSnackBar();
          await app.tap(find.byTooltip(l10n.deleteAction));
          expect(find.text(l10n.deleteBody), findsOneWidget);
          await tester.ensureVisible(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          await tester.tap(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          expect(find.text(l10n.undo), findsOneWidget);
          await app.dismissSnackBar();
          await app.tapText(l10n.skillsAdd);
          expect(find.text(l10n.skillsNewTitle), findsOneWidget);
          await app.tapText(l10n.skillLinkCertificate);
          expect(find.byType(CheckboxListTile), findsOneWidget);
          await app.tapText(l10n.skillLinkDone);
          await app.close();
        });

        testWidgets('an empty Skills list fits: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          await app.launch();
          expect(find.byType(HomeSkillsRow), findsOneWidget);
          await app.tap(find.byType(HomeSkillsRow));
          expect(find.text(r'$ ls skills/ → 0'), findsOneWidget);
          await app.close();
        });

        testWidgets('goal badges, mixed text and save failures fit: $name', (
          tester,
        ) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.goals.items.addAll([
            aGoal(
              id: 1,
              title:
                  'قراءة أربعة وعشرين كتابًا هذا العام مع ملاحظات طويلة ' * 2,
              area: 'تطوير ذاتي ومهارات طويلة الاسم',
              targetDate: DateTime(2026, 12, 5),
              updatedAt: DateTime(2026, 12, 5),
              tags: const ['قراءة', 'عادات يومية طويلة الاسم', 'books'],
              milestones: [
                GoalMilestone(
                  id: 1,
                  title: 'إنهاء الفصل الأول من الكتاب الطويل جدًا ' * 2,
                  isDone: false,
                ),
                const GoalMilestone(
                  id: 2,
                  title: 'Finish the English chapter',
                  isDone: true,
                ),
              ],
            ),
            aGoal(
              id: 2,
              title: 'Run a marathon in the spring with friends',
              targetDate: DateTime(2026, 12, 12),
              updatedAt: DateTime(2026, 12, 4),
            ),
          ]);
          await app.launch();
          expect(find.text(l10n.goalDueToday), findsOneWidget);
          expect(find.text(l10n.goalDaysLeft(7)), findsOneWidget);
          await app.tap(find.byType(HomeGoalsRow));
          expect(find.text(l10n.goalDueToday), findsOneWidget);
          expect(find.text(l10n.goalDaysLeft(7)), findsOneWidget);
          expect(
            find.text('Run a marathon in the spring with friends'),
            findsOneWidget,
          );
          await app.tap(find.textContaining('قراءة أربعة'));
          expect(find.text('Finish the English chapter'), findsOneWidget);
          await app.tap(find.byTooltip(l10n.editAction));
          expect(find.text(l10n.goalsEditTitle), findsOneWidget);
          await tester.enterText(
            find.descendant(
              of: find.byKey(const ValueKey(GoalTextField.title)),
              matching: find.byType(TextField),
            ),
            'هدف جديد with English words',
          );
          await tester.pump();
          app.goals.updateFailure = FailureKind.storageFull;
          await app.tapText(l10n.saveChanges);
          expect(find.text(l10n.storageFullBody), findsOneWidget);
          app.goals.updateFailure = FailureKind.saveFailed;
          await app.tap(find.text(l10n.saveChanges).last);
          expect(find.text(l10n.couldNotSave), findsOneWidget);
          await app.dismissSnackBar();
          app.goals.updateFailure = null;
          await app.tap(find.text(l10n.cancel).last);
          await app.tapText(l10n.discard);
          await app.close();
        });

        testWidgets('storage error fits: $name', (tester) async {
          useDevice(tester);
          seedStorage(preferences: {'installed': true, 'lockEnabled': true});
          final app = AppHarness(tester)..marker.isPresent = true;
          await app.launch();
          await app.tapText(l10n.resetApp);
          await app.tapText(l10n.cancel);
          await app.close();
        });

        testWidgets(
          'learning list, filter, detail, dialogs and undo fit: $name',
          (tester) async {
            useDevice(tester);
            seedFinishedOwner();
            final app = AppHarness(tester);
            app.skills.items.add(
              aSkill(
                id: 7,
                name: 'Dart concurrency and isolates skill name',
                level: SkillLevel.intermediate,
              ),
            );
            app.learningTopics.items.addAll([
              aLearningTopic(
                id: 1,
                title: 'A very long learning topic title that keeps going ' * 2,
                source: 'Official Dart documentation guide ' * 2,
                whatToCover: 'SendPort, ReceivePort, and worker isolates. ' * 3,
                resourceLinks: const [
                  'https://dart.dev/language/concurrency/a/very/long/path/indeed',
                  'https://api.dart.dev/dart-isolate',
                ],
                priority: LearningPriority.high,
                reviewOn: DateTime(2026, 11, 14),
                stage: LearningStage.toLearn,
                stageChangedAt: DateTime(2026, 11, 2),
                learningNotes: 'Useful notes about background isolates. ' * 3,
                isFavorite: true,
                tags: const ['a rather long tag name here', 'dart', 'async'],
              ),
              aLearningTopic(
                id: 2,
                title: 'Linked learned topic',
                priority: LearningPriority.low,
                stage: LearningStage.learned,
                stageChangedAt: DateTime(2026, 11, 5),
                linkedSkillId: 7,
              ),
            ]);
            await app.launch();
            expect(find.byType(HomeLearningRow), findsOneWidget);
            await app.tap(find.byType(HomeLearningRow));

            // Filter sheet -> active chips -> no matches -> Clear all.
            expect(
              find.textContaining(
                language == 'ar' ? 'نوفمبر 2026' : 'Nov 2026',
              ),
              findsWidgets,
            );
            expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);
            await app.tap(find.textContaining(l10n.listFilterSort));
            expect(find.text('#dart'), findsOneWidget);
            await app.tapText(l10n.learningPriorityLow);
            await app.tapText(l10n.listSortTitle);
            await app.tapText(l10n.listShowCount(0));
            expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);
            expect(find.byType(InputChip), findsNWidgets(2));
            await app.tap(
              find.widgetWithText(OutlinedButton, l10n.listClearAll),
            );

            // Open Linked learned topic first to verify // Linked skill tile.
            await app.tap(
              find.descendant(
                of: find.byType(TabBar),
                matching: find.text(l10n.learningStageLearned),
              ),
            );
            await app.tapText('Linked learned topic');
            expect(
              find.text('Dart concurrency and isolates skill name'),
              findsOneWidget,
            );
            await app.tap(find.byType(BackButton));

            // Open unlinked topic: check LTR URL, stage change -> KL-05 dialog -> Delete -> Undo.
            await app.tap(
              find.descendant(
                of: find.byType(TabBar),
                matching: find.text(l10n.learningStageToLearn),
              ),
            );
            await app.tap(find.textContaining('A very long learning topic'));
            final urlText = tester.widget<Text>(
              find.descendant(
                of: find.byType(LearningResourceLinkRow).first,
                matching: find.byType(Text),
              ),
            );
            expect(urlText.textDirection, TextDirection.ltr);
            expect(
              find.textContaining(
                language == 'ar' ? 'نوفمبر 2026' : 'Nov 2026',
              ),
              findsWidgets,
            );
            expect(find.textContaining(RegExp('[٠-٩]')), findsNothing);

            await app.tap(
              find.descendant(
                of: find.byType(LearningStageSection),
                matching: find.text(l10n.learningStageLearned),
              ),
            );
            expect(find.text(l10n.learningAddAsSkillTitle), findsOneWidget);
            await app.tapText(l10n.learningNotNow);
            expect(find.text(l10n.learningAddAsSkillAction), findsOneWidget);

            await app.tap(find.byTooltip(l10n.deleteAction));
            expect(find.text(l10n.deleteBody), findsOneWidget);
            await tester.ensureVisible(find.text(l10n.deleteConfirm));
            await app.pumpFrames();
            await tester.tap(find.text(l10n.deleteConfirm));
            await app.pumpFrames();
            expect(find.text(l10n.undo), findsOneWidget);
            await app.close();
          },
        );

        testWidgets(
          'learning empty state, forms, mixed text and home fit: $name',
          (tester) async {
            useDevice(tester);
            seedFinishedOwner();
            final app = AppHarness(tester);
            await app.launch();

            // Home shows all five area rows cleanly.
            for (final row in [
              HomeCertificatesRow,
              HomeNotesRow,
              HomeSkillsRow,
              HomeGoalsRow,
              HomeLearningRow,
            ]) {
              expect(find.byType(row), findsOneWidget);
            }

            // Empty learning list.
            await app.tap(find.byType(HomeLearningRow));
            expect(find.text(r'$ ls learning/ → 0'), findsOneWidget);

            // New form: multiple links, 8 tags, storage-full banner.
            await app.tapText(l10n.learningAdd);
            expect(find.text(l10n.learningNewTitle), findsOneWidget);
            await tester.enterText(
              find.descendant(
                of: find.byKey(const ValueKey(LearningTextField.title)),
                matching: find.byType(TextField),
              ),
              'تعلم لغة Dart with English words',
            );
            await tester.pumpAndSettle();
            await app.tapText(l10n.learningAddLink);
            for (final tag in [
              'one',
              'two',
              'three',
              'four',
              'five',
              'six',
              'seven',
              'eight',
            ]) {
              await tester.ensureVisible(find.byType(TagEditor));
              await tester.pumpAndSettle();
              await tester.enterText(
                find.descendant(
                  of: find.byType(TagEditor),
                  matching: find.byType(TextField),
                ),
                tag,
              );
              await tester.pumpAndSettle();
              await app.tapText(l10n.tagAdd);
            }
            app.learningTopics.createFailure = FailureKind.storageFull;
            await app.tapText(l10n.save);
            expect(find.text(l10n.storageFullBody), findsOneWidget);
            app.learningTopics.createFailure = null;
            await app.tapText(l10n.save);
            await app.dismissSnackBar();

            // Open created mixed-language topic and its Edit form.
            await app.tap(find.textContaining('تعلم لغة Dart'));
            await app.tap(find.byTooltip(l10n.editAction));
            expect(find.text(l10n.learningEditTitle), findsOneWidget);
            expect(find.byType(LearningStagePicker), findsOneWidget);
            expect(find.text(l10n.fieldStage), findsOneWidget);
            await app.tapText(l10n.cancel);
            await app.close();
          },
        );
      }
    }
  }

  test('Arabic year forms use Western digits and agree with the number', () {
    final l10n = lookupAppLocalizations(const Locale('ar'));
    expect(
      [
        for (final n in [0, 1, 2, 3, 11]) l10n.skillYears(n),
      ],
      ['0 سنة', 'سنة واحدة', 'سنتان', '3 سنوات', '11 سنة'],
    );
  });

  test('Arabic link-count CLDR forms use Western digits and agree', () {
    final l10n = lookupAppLocalizations(const Locale('ar'));
    expect(
      [
        for (final n in [0, 1, 2, 3, 10, 11, 99, 100, 103, 111])
          l10n.learningLinkCount(n),
      ],
      [
        '0 روابط',
        'رابط واحد',
        'رابطان',
        '3 روابط',
        '10 روابط',
        '11 رابطًا',
        '99 رابطًا',
        '100 رابط',
        '103 روابط',
        '111 رابطًا',
      ],
    );
  });
}
