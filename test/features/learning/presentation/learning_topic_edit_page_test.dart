import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_form_bloc.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_resource_links_editor.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/item_gone.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter routerOf(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(AppNavigationBar, skipOffstage: false)),
  );

  Future<AppHarness> openEdit(
    WidgetTester tester, {
    required void Function(AppHarness app) arrange,
    int id = 1,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange(app);
    await app.launch();
    routerOf(tester).go(AppRoutes.learningTopic(id));
    await tester.pumpAndSettle();
    await app.tap(find.byTooltip(l10n.editAction));
    return app;
  }

  Finder input(LearningTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  Finder linkFields() => find.descendant(
    of: find.byType(LearningResourceLinksEditor),
    matching: find.byType(TextField),
  );

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Edit opens pre-filled with Stage control and without Learning notes, saves changes preserving Learning notes and updating stageChangedAt',
    (tester) async {
      final app = await openEdit(
        tester,
        arrange: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Dart streams',
              source: 'API guide',
              whatToCover: 'Ports',
              resourceLinks: const ['https://dart.dev'],
              priority: LearningPriority.medium,
              reviewOn: DateTime(2026, 6, 1),
              stage: LearningStage.toLearn,
              learningNotes: 'Preserved notes',
              tags: const ['dart'],
            ),
          );
        },
      );

      expect(find.text(l10n.learningEditTitle), findsOneWidget);
      expect(find.text('Dart streams'), findsOneWidget);
      expect(find.text('API guide'), findsOneWidget);
      expect(find.text('Ports'), findsOneWidget);
      expect(find.text('https://dart.dev'), findsOneWidget);
      expect(find.text('1 Jun 2026'), findsOneWidget);
      expect(find.text(l10n.fieldStage), findsOneWidget);
      expect(find.text(l10n.fieldLearningNotes), findsNothing);
      expect(find.text('Preserved notes'), findsNothing);

      await type(tester, input(LearningTextField.title), 'Dart concurrency');
      await app.tapText(l10n.learningStageLearning);
      await app.tapText(l10n.saveChanges);

      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(find.text('Dart concurrency'), findsOneWidget);
      expect(find.text('Preserved notes'), findsOneWidget);
      expect(find.textContaining('Stage updated'), findsOneWidget);
      expect(app.learningTopics.items.single.stage, LearningStage.learning);
      expect(app.learningTopics.items.single.learningNotes, 'Preserved notes');
      await app.close();
    },
  );

  testWidgets(
    'unchanged Save changes / Cancel closes to detail without asking or writing; changed Cancel asks Discard',
    (tester) async {
      final app = await openEdit(
        tester,
        arrange: (app) => app.learningTopics.items.add(
          aLearningTopic(id: 1, title: 'Dart', resourceLinks: const []),
        ),
      );

      // Empty resourceLinks seeds 1 empty row.
      expect(linkFields(), findsOneWidget);

      await app.tapText(l10n.saveChanges);
      expect(find.text(l10n.savedTitle), findsNothing);
      expect(app.learningTopics.updated, isEmpty);
      expect(find.text('// Stage'), findsOneWidget);

      // Edit again, change title, Cancel asks Discard.
      await app.tap(find.byTooltip(l10n.editAction));
      await type(tester, input(LearningTextField.title), 'Changed');
      await app.tapText(l10n.cancel);
      expect(find.text(l10n.discardTitle), findsOneWidget);
      await app.tapText(l10n.discard);
      expect(find.text('Dart'), findsOneWidget);
      expect(app.learningTopics.items.single.title, 'Dart');

      await app.close();
    },
  );

  testWidgets(
    'invalid title or link shows inline errors; gone on save shows ItemGone',
    (tester) async {
      final app = await openEdit(
        tester,
        arrange: (app) =>
            app.learningTopics.items.add(aLearningTopic(id: 1, title: 'Dart')),
      );

      await type(tester, input(LearningTextField.title), ' ');
      await type(tester, linkFields().first, 'bad');
      await app.tapText(l10n.saveChanges);
      expect(find.text(l10n.titleRequired), findsOneWidget);
      expect(find.text(l10n.badLink), findsOneWidget);

      await type(tester, input(LearningTextField.title), 'Dart 2');
      await type(tester, linkFields().first, 'https://dart.dev');
      await app.learningTopics.delete(1);
      await app.tapText(l10n.saveChanges);
      expect(find.byType(ItemGone), findsOneWidget);

      await app.close();
    },
  );
}
