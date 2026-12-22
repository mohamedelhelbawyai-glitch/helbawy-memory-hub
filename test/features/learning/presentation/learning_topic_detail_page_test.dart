import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_learning_row.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/usecases/change_learning_stage.dart';
import 'package:my_hub/features/learning/domain/usecases/get_learning_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/link_skill_to_topic.dart';
import 'package:my_hub/features/learning/domain/usecases/open_learning_link.dart';
import 'package:my_hub/features/learning/domain/usecases/save_learning_notes.dart';
import 'package:my_hub/features/learning/domain/usecases/set_learning_topic_favorite.dart';
import 'package:my_hub/features/learning/domain/usecases/watch_learning_topics.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_detail_cubit.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_linked_skill_section.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_notes_section.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_stage_section.dart';
import 'package:my_hub/features/learning/presentation/widgets/skill_prompt_request_listener.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/shared/widgets/item_gone.dart';
import 'package:my_hub/shared/widgets/shimmer_container.dart';
import 'package:my_hub/shared/widgets/storage_full_banner.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../../support/app_harness.dart';
import '../../../support/certificate_fakes.dart';
import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  Future<AppHarness> openDetail(
    WidgetTester tester, {
    required void Function(AppHarness app) seed,
    String title = 'Dart isolates',
    String? tab,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    seed(app);
    await app.launch();
    await app.tap(find.byType(HomeLearningRow));
    if (tab != null) await app.tapText(tab);
    await app.tapText(title);
    return app;
  }

  testWidgets(
    'shows priority badge, caption, wrapping title, tags, facts card with dashes when unset, and hides empty links and whatToCover',
    (tester) async {
      final app = await openDetail(
        tester,
        seed: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart isolates',
              source: null,
              whatToCover: null,
              resourceLinks: const [],
              priority: LearningPriority.high,
              reviewOn: null,
              tags: const ['dart', 'concurrency'],
            ),
          );
        },
      );

      expect(find.text('Dart isolates'), findsOneWidget);
      expect(find.text('High'), findsNWidgets(2)); // badge + facts card
      expect(find.text('dart'), findsOneWidget);
      expect(find.text('concurrency'), findsOneWidget);
      expect(find.text('// Source'), findsOneWidget);
      expect(find.text('// Priority'), findsOneWidget);
      expect(find.text('// Review on'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(2));
      expect(find.text('// Resource links'), findsNothing);
      expect(find.text('// What to cover'), findsNothing);
      expect(find.text('// Learning notes'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'shows filled source, formatted reviewOn date, whatToCover, and resource links (stripped scheme, LTR, launches full URL, reports launch failure)',
    (tester) async {
      final app = await openDetail(
        tester,
        seed: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart isolates',
              source: 'Official docs',
              whatToCover: 'Spawn and SendPort',
              reviewOn: DateTime(2026, 5, 14),
              resourceLinks: const [
                'https://dart.dev/language/concurrency',
                'http://example.com/guide',
              ],
            ),
          );
        },
      );

      expect(find.text('Official docs'), findsOneWidget);
      expect(find.text('14 May 2026'), findsOneWidget);
      expect(find.text('// What to cover'), findsOneWidget);
      expect(find.text('Spawn and SendPort'), findsOneWidget);
      expect(find.text('// Resource links'), findsOneWidget);

      final firstLinkText = tester.widget<Text>(
        find.text('dart.dev/language/concurrency'),
      );
      expect(firstLinkText.textDirection, TextDirection.ltr);
      expect(find.text('example.com/guide'), findsOneWidget);

      await app.tapText('dart.dev/language/concurrency');
      expect(app.links.opened, [
        Uri.parse('https://dart.dev/language/concurrency'),
      ]);

      app.links.fails = true;
      await app.tapText('example.com/guide');
      expect(find.text('Could not open the link.'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'stage control hides caption until changed, saves immediately, no-ops on same stage, reverts on failure, and preserves unsaved learning notes',
    (tester) async {
      final app = await openDetail(
        tester,
        seed: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart isolates',
              stage: LearningStage.toLearn,
            ),
          );
        },
      );

      expect(find.textContaining('Stage updated'), findsNothing);

      // Type unsaved notes first.
      await tester.enterText(
        find.descendant(
          of: find.byType(LearningNotesSection),
          matching: find.byType(TextField),
        ),
        'My draft notes',
      );
      await tester.pump();

      // Tapping already-selected stage is a no-op.
      await app.tap(
        find.descendant(
          of: find.byType(LearningStageSection),
          matching: find.text('To learn'),
        ),
      );
      expect(find.textContaining('Stage updated'), findsNothing);

      // Tapping Learning saves immediately, shows date, and keeps unsaved notes.
      await app.tap(
        find.descendant(
          of: find.byType(LearningStageSection),
          matching: find.text('Learning'),
        ),
      );
      expect(find.textContaining('Stage updated'), findsOneWidget);
      expect(app.learningTopics.items.single.stage, LearningStage.learning);
      expect(find.text('My draft notes'), findsOneWidget);

      // Stage save failure reverts and shows Could not save.
      app.learningTopics.stageFailure = FailureKind.saveFailed;
      await app.tap(
        find.descendant(
          of: find.byType(LearningStageSection),
          matching: find.text('Learned'),
        ),
      );
      expect(find.text('Could not save. Try again.'), findsOneWidget);
      expect(app.learningTopics.items.single.stage, LearningStage.learning);

      await app.close();
    },
  );

  testWidgets(
    'learning notes Save notes enables on edit, saves trimmed with Saved snackbar, shows StorageFullBanner, and asks Discard on Back',
    (tester) async {
      final app = await openDetail(
        tester,
        seed: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart isolates',
              learningNotes: 'Initial',
            ),
          );
        },
      );

      final saveButtonFinder = find.widgetWithText(FilledButton, 'Save notes');
      expect(tester.widget<FilledButton>(saveButtonFinder).onPressed, isNull);

      final notesField = find.descendant(
        of: find.byType(LearningNotesSection),
        matching: find.byType(TextField),
      );
      await tester.enterText(notesField, '  Learned SendPort  ');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(saveButtonFinder).onPressed,
        isNotNull,
      );

      // Storage full banner with Try again keeps typed notes.
      app.learningTopics.notesFailure = FailureKind.storageFull;
      await app.tap(saveButtonFinder);
      expect(find.byType(StorageFullBanner), findsOneWidget);
      expect(find.text('  Learned SendPort  '), findsOneWidget);

      // Retry saves trimmed notes and disables button again.
      app.learningTopics.notesFailure = null;
      await app.tapText('Try again');
      expect(find.byType(StorageFullBanner), findsNothing);
      expect(find.text('Saved'), findsOneWidget);
      expect(app.learningTopics.items.single.learningNotes, 'Learned SendPort');
      expect(tester.widget<FilledButton>(saveButtonFinder).onPressed, isNull);

      // Clearing previously saved notes enables Save notes and saves null.
      await app.dismissSnackBar();
      await tester.enterText(notesField, '');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(saveButtonFinder).onPressed,
        isNotNull,
      );
      await app.tap(saveButtonFinder);
      expect(app.learningTopics.items.single.learningNotes, isNull);
      expect(tester.widget<FilledButton>(saveButtonFinder).onPressed, isNull);

      // Unsaved notes + Back asks Discard your changes?
      await tester.enterText(notesField, 'Unsaved work');
      await tester.pump();
      await app.tap(find.byType(BackButton));
      expect(find.text('Discard your changes?'), findsOneWidget);
      await app.tapText('Keep editing');
      expect(find.text('Unsaved work'), findsOneWidget);

      await app.tap(find.byType(BackButton));
      await app.tapText('Discard');
      expect(find.text(r'$ ls learning/'), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'linked skill tile shows live name & level (even if moved back), pushes skill detail, hides when soft-deleted, and handles gone skill',
    (tester) async {
      final app = await openDetail(
        tester,
        tab: 'Learning',
        seed: (app) {
          app.skills.items.add(
            aSkill(id: 7, name: 'Dart', level: SkillLevel.intermediate),
          );
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart isolates',
              stage: LearningStage.learning,
              linkedSkillId: 7,
            ),
          );
        },
      );

      expect(find.text('// Linked skill'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(LearningLinkedSkillSection),
          matching: find.text('Dart'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(LearningLinkedSkillSection),
          matching: find.text('Intermediate'),
        ),
        findsOneWidget,
      );

      // Tap linked skill tile → pushes skill detail; Back returns to topic detail.
      await app.tap(
        find.descendant(
          of: find.byType(LearningLinkedSkillSection),
          matching: find.text('Dart'),
        ),
      );
      expect(find.text('// Level'), findsOneWidget);
      await app.tap(find.byType(BackButton));
      expect(find.text('// Linked skill'), findsOneWidget);

      // If skill is deleted right before tap, tapping shows Skills' ItemGone.
      app.skills.items.clear();
      await app.tap(
        find.descendant(
          of: find.byType(LearningLinkedSkillSection),
          matching: find.text('Dart'),
        ),
      );
      expect(find.byType(ItemGone), findsOneWidget);
      await app.tap(find.byType(BackButton));

      // Soft-deleted skill with change notification hides the tile on topic detail.
      app.skills.notifyChanged();
      await tester.pumpAndSettle();
      expect(find.text('// Linked skill'), findsNothing);

      await app.close();
    },
  );

  testWidgets('loading, read error, gone topic, and star toggle on detail', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.learningTopics.items.add(aLearningTopic(id: 1, title: 'Dart isolates'));
    await app.launch();
    await app.tap(find.byType(HomeLearningRow));

    final hold = app.learningTopics.holdReads = Completer<void>();
    await tester.tap(find.text('Dart isolates'));
    await app.pumpFrames();
    expect(find.byType(ShimmerContainer), findsNWidgets(3));

    hold.complete();
    await tester.pumpAndSettle();

    // Star on detail.
    await app.tap(find.byTooltip('Add to favorites'));
    expect(app.learningTopics.items.single.isFavorite, isTrue);
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);

    // Read error on reload → StoredDataError → retry recovers.
    app.learningTopics.isUnreadable = true;
    app.learningTopics.notifyChanged();
    await tester.pumpAndSettle();
    expect(find.byType(StoredDataError), findsOneWidget);

    app.learningTopics.isUnreadable = false;
    await app.tapText('Try again');
    expect(find.text('Dart isolates'), findsOneWidget);

    // Deleting topic shows ItemGone with Back to list.
    await app.learningTopics.delete(1);
    await tester.pumpAndSettle();
    expect(find.byType(ItemGone), findsOneWidget);
    expect(find.text('This item is gone'), findsOneWidget);
    await app.tapText('Back to list');
    expect(find.text(r'$ ls learning/'), findsOneWidget);

    await app.close();
  });

  group('Edit and KL-05 Add as skill', () {
    testWidgets(
      'tapping Edit with unsaved Learning notes asks Discard before navigating',
      (tester) async {
        final app = await openDetail(
          tester,
          seed: (app) {
            app.learningTopics.items.add(
              aLearningTopic(
                id: 1,
                title: 'Dart isolates',
                learningNotes: 'Saved',
              ),
            );
          },
        );

        await tester.enterText(
          find.descendant(
            of: find.byType(LearningNotesSection),
            matching: find.byType(TextField),
          ),
          'Unsaved edit',
        );
        await tester.pump();

        await app.tap(find.byTooltip('Edit this item'));
        expect(find.text('Discard your changes?'), findsOneWidget);
        await app.tapText('Keep editing');
        expect(find.text('Unsaved edit'), findsOneWidget);

        await app.tap(find.byTooltip('Edit this item'));
        await app.tapText('Discard');
        expect(find.text('Edit topic'), findsOneWidget);

        await app.close();
      },
    );

    testWidgets(
      'moving stage to Learned opens Add as a skill? dialog, Not now keeps detail button, non-Learned shows neither',
      (tester) async {
        final app = await openDetail(
          tester,
          seed: (app) {
            app.learningTopics.items.add(
              aLearningTopic(
                id: 1,
                title: 'Dart isolates',
                stage: LearningStage.toLearn,
                learningNotes: null,
                whatToCover: 'Fallback cover text',
              ),
            );
          },
        );

        expect(find.text('Add as skill'), findsNothing);

        await app.tap(
          find.descendant(
            of: find.byType(LearningStageSection),
            matching: find.text('Learned'),
          ),
        );
        expect(find.text('Add as a skill?'), findsOneWidget);
        await app.tapText('Not now');
        expect(find.text('Add as a skill?'), findsNothing);
        expect(find.text('Add as skill'), findsOneWidget);

        // Tapping detail Add as skill pre-fills from What to cover fallback and saves skill.
        await app.tapText('Add as skill');
        expect(find.text('New skill'), findsOneWidget);
        expect(find.text('Dart isolates'), findsOneWidget);
        expect(find.text('Fallback cover text'), findsOneWidget);

        await app.tapText('Save');
        expect(find.text('// Linked skill'), findsOneWidget);
        expect(find.text('Add as skill'), findsNothing);
        expect(app.skills.items, hasLength(1));

        await app.close();
      },
    );

    testWidgets(
      'Add as skill with unsaved Learning notes asks Discard first and pre-fills from saved notes (or empty if both empty)',
      (tester) async {
        final app = await openDetail(
          tester,
          tab: 'Learned',
          title: 'Empty notes topic',
          seed: (app) {
            app.learningTopics.items.add(
              aLearningTopic(
                id: 1,
                title: 'Empty notes topic',
                stage: LearningStage.learned,
                learningNotes: null,
                whatToCover: null,
              ),
            );
          },
        );

        await tester.enterText(
          find.descendant(
            of: find.byType(LearningNotesSection),
            matching: find.byType(TextField),
          ),
          'Unsaved note',
        );
        await tester.pump();

        await app.tapText('Add as skill');
        expect(find.text('Discard your changes?'), findsOneWidget);
        await app.tapText('Keep editing');
        expect(find.text('Unsaved note'), findsOneWidget);

        await app.tapText('Add as skill');
        await app.tapText('Discard');
        expect(find.text('New skill'), findsOneWidget);
        expect(find.text('Unsaved note'), findsNothing);
        await app.tapText('Cancel');

        await app.close();
      },
    );

    testWidgets(
      'link-save failure keeps new skill and shows Could not save; topic gone shows ItemGone',
      (tester) async {
        final app = await openDetail(
          tester,
          tab: 'Learned',
          seed: (app) {
            app.learningTopics.items.add(
              aLearningTopic(
                id: 1,
                title: 'Dart isolates',
                stage: LearningStage.learned,
              ),
            );
          },
        );

        app.learningTopics.linkSkillFailure = FailureKind.saveFailed;
        await app.tapText('Add as skill');
        await app.tapText('Save');
        expect(find.text('Could not save. Try again.'), findsOneWidget);
        expect(app.skills.items, hasLength(1));
        expect(app.learningTopics.items.single.linkedSkillId, isNull);

        await app.dismissSnackBar();
        app.learningTopics.linkSkillFailure = null;
        await app.tapText('Add as skill');
        // Topic is deleted while the New skill form is open.
        await app.learningTopics.delete(1);
        await app.tapText('Save');
        await app.tapText('Save anyway');
        expect(find.byType(ItemGone), findsOneWidget);
        expect(app.skills.items, hasLength(2));

        await app.close();
      },
    );

    testWidgets(
      'SkillPromptRequestListener waits until Loaded and canAddAsSkill before consuming token once (P-M1)',
      (tester) async {
        final repo = FakeLearningTopicRepository()
          ..items.add(aLearningTopic(id: 1, stage: LearningStage.learning))
          ..holdReads = Completer<void>();
        final clock = TestClock();
        final cubit = LearningTopicDetailCubit(
          1,
          getTopic: GetLearningTopic(repo),
          watchTopics: WatchLearningTopics(repo),
          setFavorite: SetLearningTopicFavorite(repo),
          changeStage: ChangeLearningStage(repo),
          saveNotes: SaveLearningNotes(repo),
          linkSkill: LinkSkillToTopic(repo),
          openLink: OpenLearningLink(FakeLinks()),
          clock: clock.call,
        );
        addTearDown(cubit.close);
        unawaited(cubit.load());

        var promptCount = 0;
        Widget buildHost(int? token) => MaterialApp(
          theme: AppTheme.light,
          home: BlocProvider.value(
            value: cubit,
            child: SkillPromptRequestListener(
              offerSkillToken: token,
              onPrompt: () => promptCount++,
              child: const SizedBox.shrink(),
            ),
          ),
        );

        // Still loading when token arrives -> must NOT fire or consume token yet.
        await tester.pumpWidget(buildHost(42));
        expect(promptCount, 0);

        // Loads as Learning (canAddAsSkill == false) -> still NOT consumed.
        repo.holdReads!.complete();
        await tester.pumpAndSettle();
        expect(promptCount, 0);

        // Topic updates to Learned (unlinked) -> NOW consumes token and fires once.
        repo.holdReads = null;
        await repo.updateStage(1, LearningStage.learned);
        await tester.pumpAndSettle();
        expect(promptCount, 1);

        // Rebuilding with same token does not re-fire.
        await tester.pumpWidget(buildHost(42));
        await tester.pumpAndSettle();
        expect(promptCount, 1);
      },
    );
  });
}
