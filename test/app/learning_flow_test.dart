import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_learning_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_skills_row.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_form_bloc.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_linked_skill_section.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_notes_section.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_resource_links_editor.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_stage_section.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_form_bloc.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/learning_fakes.dart';
import '../support/skill_fakes.dart';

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

  Future<void> openLearning(AppHarness app) =>
      app.tap(find.byType(HomeLearningRow));

  Finder topicField(LearningTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  Finder skillField(SkillTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  Finder linkFields() => find.descendant(
    of: find.byType(LearningResourceLinksEditor),
    matching: find.byType(TextField),
  );

  Finder notesField() => find.descendant(
    of: find.byType(LearningNotesSection),
    matching: find.byType(TextField),
  );

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Home -> add topic with priority, review date, http/https links + blank row -> sorted To learn -> stage, notes, browser link, edit',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Low topic',
              priority: LearningPriority.low,
            ),
          );
        },
      );

      await openLearning(app);
      await app.tapText(l10n.learningAdd);
      await type(tester, topicField(LearningTextField.title), 'Dart isolates');
      await type(tester, topicField(LearningTextField.source), 'Official docs');
      await type(
        tester,
        topicField(LearningTextField.whatToCover),
        'Spawn and SendPort',
      );
      await type(
        tester,
        linkFields().first,
        ' https://dart.dev/language/concurrency ',
      );
      await app.tapText(l10n.learningAddLink);
      await type(tester, linkFields().at(1), 'http://example.com/guide');
      await app.tapText(l10n.learningAddLink); // blank row ignored
      await app.tapText(l10n.learningPriorityHigh);
      await app.tapText(l10n.datePick);
      await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('15')),
      );
      await app.tapText('OK');
      await app.tapText(l10n.save);

      // Lands on To learn tab with High topic above Low topic.
      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
      expect(
        tester.getTopLeft(find.text('Dart isolates')).dy,
        lessThan(tester.getTopLeft(find.text('Low topic')).dy),
      );
      expect(app.learningTopics.items.last.resourceLinks, [
        'https://dart.dev/language/concurrency',
        'http://example.com/guide',
      ]);

      // Open detail, change stage immediately, save notes, open link.
      await app.dismissSnackBar();
      await app.tapText('Dart isolates');
      await app.tap(
        find.descendant(
          of: find.byType(LearningStageSection),
          matching: find.text(l10n.learningStageLearning),
        ),
      );
      expect(find.textContaining('Stage updated'), findsOneWidget);

      await type(tester, notesField(), '  Isolates communicate via SendPort  ');
      await app.tapText(l10n.learningSaveNotes);
      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(
        app.learningTopics.items.last.learningNotes,
        'Isolates communicate via SendPort',
      );

      await app.dismissSnackBar();
      await app.tapText('dart.dev/language/concurrency');
      expect(app.links.opened, [
        Uri.parse('https://dart.dev/language/concurrency'),
      ]);

      // Edit topic preserves learning notes and updates updatedAt.
      final beforeUpdate = app.learningTopics.items.last.updatedAt;
      await app.tap(find.byTooltip(l10n.editAction));
      await type(
        tester,
        topicField(LearningTextField.title),
        'Dart concurrency',
      );
      await app.tapText(l10n.saveChanges);
      expect(find.text('Dart concurrency'), findsOneWidget);
      expect(
        app.learningTopics.items.last.learningNotes,
        'Isolates communicate via SendPort',
      );
      expect(
        app.learningTopics.items.last.updatedAt.isAfter(beforeUpdate),
        isTrue,
      );

      await app.close();
    },
  );

  testWidgets(
    'form entries and unsaved learning notes survive background and App lock, and are lost on app close',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) =>
            app.learningTopics.items.add(aLearningTopic(id: 1, title: 'Saved')),
      );

      await openLearning(app);
      await app.tapText(l10n.learningAdd);
      await type(tester, topicField(LearningTextField.title), 'Draft title');

      await app.background(_brief);
      expect(find.text(_lockTitle), findsNothing);
      expect(find.text('Draft title'), findsOneWidget);

      await app.background(_away);
      expect(find.text(_lockTitle), findsOneWidget);
      await app.enterPin('1234');
      expect(find.text(l10n.learningNewTitle), findsOneWidget);
      expect(find.text('Draft title'), findsOneWidget);

      // Close & relaunch loses unsaved form draft.
      await app.launch();
      await app.enterPin('1234');
      expect(app.learningTopics.items, hasLength(1));

      // Unsaved learning notes survive App lock, lost on close.
      await openLearning(app);
      await app.tapText('Saved');
      await type(tester, notesField(), 'Temporary notes');
      await app.background(_away);
      expect(find.text(_lockTitle), findsOneWidget);
      await app.enterPin('1234');
      expect(find.text('Temporary notes'), findsOneWidget);

      await app.launch();
      await app.enterPin('1234');
      await openLearning(app);
      await app.tapText('Saved');
      expect(find.text('Temporary notes'), findsNothing);

      await app.close();
    },
  );

  testWidgets(
    'KL-05 end-to-end: stage to Learned -> prompt -> pre-filled skill -> link -> soft-delete hides & Undo restores -> move back keeps link without re-prompt',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart isolates',
              stage: LearningStage.learning,
              learningNotes: 'Saved learning notes',
              whatToCover: 'Fallback',
            ),
          );
        },
      );

      await openLearning(app);
      await app.tapText(l10n.learningStageLearning);
      await app.tapText('Dart isolates');

      // Type unsaved notes and move stage to Learned -> prompt opens -> L2 asks Discard.
      await type(tester, notesField(), 'Unsaved addition');
      await app.tap(
        find.descendant(
          of: find.byType(LearningStageSection),
          matching: find.text(l10n.learningStageLearned),
        ),
      );
      expect(find.text(l10n.learningAddAsSkillTitle), findsOneWidget);
      await app.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(l10n.learningAddAsSkillAction),
        ),
      );
      expect(find.text(l10n.discardTitle), findsOneWidget);
      await app.tapText(l10n.discard);

      // Pre-filled New skill uses saved learning notes (not the discarded unsaved text).
      expect(find.text(l10n.skillsNewTitle), findsOneWidget);
      expect(find.text('Dart isolates'), findsOneWidget);
      expect(find.text('Saved learning notes'), findsOneWidget);
      expect(find.text('Unsaved addition'), findsNothing);

      await app.tapText(l10n.save);
      expect(find.text('// Linked skill'), findsOneWidget);
      expect(app.skills.items, hasLength(1));
      expect(app.learningTopics.items.single.stage, LearningStage.learned);

      // Tapping linked skill opens Skills detail; Back returns to topic detail.
      await app.dismissSnackBar();
      await app.tap(
        find.descendant(
          of: find.byType(LearningLinkedSkillSection),
          matching: find.text('Dart isolates'),
        ),
      );
      expect(find.text('// Level'), findsOneWidget);
      await app.tap(find.byType(BackButton));
      expect(find.text('// Linked skill'), findsOneWidget);

      // Move linked topic back to Learning and back to Learned: link stays visible, NO re-prompt.
      await app.tap(
        find.descendant(
          of: find.byType(LearningStageSection),
          matching: find.text(l10n.learningStageLearning),
        ),
      );
      expect(find.text('// Linked skill'), findsOneWidget);
      await app.tap(
        find.descendant(
          of: find.byType(LearningStageSection),
          matching: find.text(l10n.learningStageLearned),
        ),
      );
      expect(find.text(l10n.learningAddAsSkillTitle), findsNothing);
      expect(find.text('// Linked skill'), findsOneWidget);

      // Soft-delete the linked skill in Skills -> link hides without changing topic updatedAt -> Undo brings link back.
      final updatedAtBeforeSkillDelete =
          app.learningTopics.items.single.updatedAt;
      await app.tap(find.byType(BackButton));
      await app.tap(find.byType(BackButton));
      await app.tap(find.byType(HomeSkillsRow));
      await app.tapText('Dart isolates');
      await app.tap(find.byTooltip(l10n.deleteAction));
      await tester.tap(find.text(l10n.deleteConfirm));
      await app.pumpFrames();

      // Navigate back to topic detail while skill is soft-deleted (Undo still live).
      expect(
        app.learningTopics.items.single.updatedAt,
        updatedAtBeforeSkillDelete,
      );
      await tester.tap(find.widgetWithText(TextButton, l10n.undo));
      await tester.pumpAndSettle();

      // Back to Home -> To learn -> Learned tab -> topic detail shows link restored.
      await app.tap(find.byType(BackButton));
      await app.tap(find.byType(BackButton));
      await openLearning(app);
      await app.tapText(l10n.learningStageLearned);
      await app.tapText('Dart isolates');
      expect(find.text('// Linked skill'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'KL-05 Edit to Learned offers prompt, M1 duplicate Open existing returns Back to topic detail, and restart keeps all fields',
    (tester) async {
      final app = await unlocked(
        tester,
        arrange: (app) {
          app.skills.items.add(aSkill(id: 4, name: 'Dart'));
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart',
              stage: LearningStage.toLearn,
              learningNotes: null,
              whatToCover: 'Core syntax',
            ),
          );
        },
      );

      await openLearning(app);
      await app.tapText('Dart');
      await app.tap(find.byTooltip(l10n.editAction));

      // Add a tag, change stage to Learned, and save -> Edit hands off offerSkillToken -> dialog opens.
      final tagInput = find.descendant(
        of: find.byType(TagEditor),
        matching: find.byType(TextField),
      );
      await type(tester, tagInput, 'lang');
      await app.tapText(l10n.tagAdd);
      await app.tapText(l10n.learningStageLearned);
      await app.tapText(l10n.saveChanges);

      expect(find.text(l10n.learningAddAsSkillTitle), findsOneWidget);
      await app.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(l10n.learningAddAsSkillAction),
        ),
      );
      expect(find.text(l10n.skillsNewTitle), findsOneWidget);
      expect(find.text('Core syntax'), findsOneWidget);

      // M1 untouched duplicate -> Open existing skips Discard, pops null, opens existing skill, Back returns to topic detail.
      await app.tapText(l10n.save);
      expect(find.text(l10n.skillDuplicateTitle), findsOneWidget);
      await app.tapText(l10n.skillOpenExisting);
      expect(find.text(l10n.discardTitle), findsNothing);
      expect(find.text('// Level'), findsOneWidget);
      await app.tap(find.byType(BackButton));
      expect(find.text('// Stage'), findsOneWidget);
      expect(find.text(l10n.learningAddAsSkillAction), findsOneWidget);

      // M1 edited duplicate -> Open existing asks Discard, pops null, opens existing skill, Back returns to topic detail.
      await app.tapText(l10n.learningAddAsSkillAction);
      await type(tester, skillField(SkillTextField.notes), 'Edited notes');
      await app.tapText(l10n.save);
      await app.tapText(l10n.skillOpenExisting);
      expect(find.text(l10n.discardTitle), findsOneWidget);
      await app.tapText(l10n.discard);
      expect(find.text('// Level'), findsOneWidget);
      await app.tap(find.byType(BackButton));
      expect(find.text('// Stage'), findsOneWidget);

      // Star the topic and simulate restart -> every field persists.
      await app.tap(find.byTooltip(l10n.learningFavoriteAdd));
      final beforeRestart = app.learningTopics.items.single;
      await app.launch();
      await app.enterPin('1234');
      expect(app.learningTopics.items.single, beforeRestart);
      expect(app.links.opened, isEmpty);

      await app.close();
    },
  );
}
