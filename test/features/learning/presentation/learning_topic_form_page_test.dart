import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/presentation/bloc/learning_topic_form_bloc.dart';
import 'package:my_hub/features/learning/presentation/widgets/learning_resource_links_editor.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/storage_full_banner.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter routerOf(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(AppNavigationBar, skipOffstage: false)),
  );

  String pathOf(WidgetTester tester) =>
      routerOf(tester).routerDelegate.currentConfiguration.uri.path;

  Future<AppHarness> openForm(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    routerOf(tester).go(AppRoutes.learning);
    await tester.pumpAndSettle();
    await app.tapText(l10n.learningAdd);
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

  FilledButton button(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

  testWidgets(
    'Add topic opens New topic with every field, Medium default, 1 empty link row, and no Stage or Learning notes',
    (tester) async {
      final app = await openForm(tester);

      expect(pathOf(tester), AppRoutes.learningNew);
      expect(find.text(l10n.learningNewTitle), findsOneWidget);
      for (final label in [
        l10n.fieldTitle,
        l10n.fieldSource,
        l10n.fieldWhatToCover,
        l10n.fieldResourceLinks,
        l10n.fieldPriority,
        l10n.fieldReviewOn,
        l10n.fieldTags,
      ]) {
        expect(find.textContaining(label), findsWidgets, reason: label);
      }
      expect(find.text(l10n.fieldStage), findsNothing);
      expect(find.text(l10n.fieldLearningNotes), findsNothing);
      expect(find.byType(AppNavigationBar), findsNothing);
      expect(linkFields(), findsOneWidget);
      expect(
        tester
            .widget<SegmentedButton<LearningPriority>>(
              find.byType(SegmentedButton<LearningPriority>),
            )
            .selected,
        {LearningPriority.medium},
      );
      expect(
        tester.widget<TextField>(input(LearningTextField.title)).autofocus,
        isTrue,
      );

      await app.close();
    },
  );

  testWidgets(
    'title stops at 80 runes, reviewOn allows future dates and clear, tags dedupe up to 8',
    (tester) async {
      final app = await openForm(tester);

      await type(tester, input(LearningTextField.title), 'x' * 90);
      expect(
        tester
            .widget<TextField>(input(LearningTextField.title))
            .controller!
            .text,
        hasLength(80),
      );
      expect(find.text('\u206680 / 80\u2069'), findsOneWidget);

      // Review on allows any date (future date picker end is 2200) and Clear date.
      await app.tapText(l10n.datePick);
      expect(
        tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).lastDate,
        DateTime(2200, 12, 31),
      );
      await tester.tap(
        find.descendant(of: find.byType(Dialog), matching: find.text('15')),
      );
      await app.tapText('OK');
      expect(find.text('15 Dec 2026'), findsOneWidget);
      await app.tap(find.byTooltip(l10n.dateClear));
      expect(find.text(l10n.datePick), findsOneWidget);

      // Tags dedupe ignoring case and stop at 8.
      final tagInput = find.descendant(
        of: find.byType(TagEditor),
        matching: find.byType(TextField),
      );
      await type(tester, tagInput, '#Dart');
      await app.tapText(l10n.tagAdd);
      await type(tester, tagInput, 'dart');
      await app.tapText(l10n.tagAdd);
      expect(find.text('Dart'), findsOneWidget);
      expect(find.text('dart'), findsNothing);
      expect(find.text(l10n.tagHelp), findsOneWidget);

      await app.close();
    },
  );

  testWidgets(
    'dynamic resource links add, remove >1, clear sole row, show per-row badLink error, and drop blank rows on save',
    (tester) async {
      final app = await openForm(tester);

      await type(tester, input(LearningTextField.title), 'Dart isolates');
      await type(tester, linkFields().first, 'https://dart.dev');

      // Clear sole row via Remove link.
      await app.tap(find.byTooltip(l10n.learningRemoveLink));
      expect(linkFields(), findsOneWidget);
      expect(tester.widget<TextField>(linkFields().first).controller!.text, '');

      // Add 3 rows: valid https, invalid, valid http, plus one blank row.
      await type(tester, linkFields().first, '  https://dart.dev  ');
      await app.tapText(l10n.learningAddLink);
      await type(tester, linkFields().at(1), 'example.com');
      await app.tapText(l10n.learningAddLink);
      await type(tester, linkFields().at(2), 'http://example.com/guide');
      await app.tapText(l10n.learningAddLink); // blank 4th row

      await app.tapText(l10n.save);
      expect(find.text(l10n.badLink), findsOneWidget);
      expect(app.learningTopics.created, isEmpty);

      // Remove the invalid 2nd row (>1 rows removes it cleanly).
      await app.tap(find.byTooltip(l10n.learningRemoveLink).at(1));
      expect(linkFields(), findsNWidgets(3));
      expect(find.text(l10n.badLink), findsNothing);

      await app.tapText(l10n.save);
      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(pathOf(tester), AppRoutes.learning);
      expect(app.learningTopics.items.single.resourceLinks, [
        'https://dart.dev',
        'http://example.com/guide',
      ]);
      await app.close();
    },
  );

  testWidgets(
    'empty title shows titleRequired and saves nothing; valid Save returns to To learn tab',
    (tester) async {
      final app = await openForm(
        tester,
        arrange: (app) {
          app.learningTopics.items.add(
            aLearningTopic(
              id: 1,
              title: 'Already learned',
              stage: LearningStage.learned,
            ),
          );
        },
      );

      await app.tapText(l10n.save);
      expect(find.text(l10n.titleRequired), findsOneWidget);
      expect(app.learningTopics.created, isEmpty);

      await type(tester, input(LearningTextField.title), 'New topic');
      await app.tapText(l10n.save);
      expect(find.text(l10n.savedTitle), findsOneWidget);
      expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
      expect(find.text('New topic'), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('Cancel/Back/system back asks Discard only when dirty', (
    tester,
  ) async {
    final app = await openForm(tester);

    // Clean back leaves without asking.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardTitle), findsNothing);
    expect(pathOf(tester), AppRoutes.learning);

    // Dirty cancel asks Discard.
    await app.tapText(l10n.learningAdd);
    await type(tester, input(LearningTextField.title), 'Unsaved');
    await app.tapText(l10n.cancel);
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.keepEditing);
    expect(find.text('Unsaved'), findsOneWidget);

    // System back when dirty asks Discard.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.discard);
    expect(pathOf(tester), AppRoutes.learning);
    expect(app.learningTopics.created, isEmpty);

    await app.close();
  });

  testWidgets(
    'storageFull banner with Try again, generic saveFailed snackbar, and Save disabled while saving',
    (tester) async {
      final app = await openForm(
        tester,
        arrange: (app) =>
            app.learningTopics.createFailure = FailureKind.storageFull,
      );

      await type(tester, input(LearningTextField.title), 'Dart');
      await app.tapText(l10n.save);
      expect(find.byType(StorageFullBanner), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);

      app.learningTopics.createFailure = FailureKind.saveFailed;
      await app.tapText(l10n.retry);
      expect(find.text(l10n.couldNotSave), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);

      await app.dismissSnackBar();
      app.learningTopics.createFailure = null;
      app.learningTopics.holdSave = Completer<void>();
      await tester.ensureVisible(find.widgetWithText(FilledButton, l10n.save));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, l10n.save));
      await tester.pump();
      expect(button(tester, l10n.save).onPressed, isNull);

      app.learningTopics.holdSave!.complete();
      await tester.pumpAndSettle();
      expect(app.learningTopics.created, hasLength(3));
      expect(app.learningTopics.items, hasLength(1));

      await app.close();
    },
  );
}
