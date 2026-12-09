import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/storage_full_banner.dart';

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
    await app.tap(find.byType(HomeNotesRow));
    await app.tapText(l10n.notesAdd);
    return app;
  }

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  final titleInput = find.descendant(
    of: find.byKey(const ValueKey('note-title')),
    matching: find.byType(TextField),
  );

  testWidgets('opens with the cursor in Title and the fields', (tester) async {
    final app = await openForm(tester);

    expect(find.text(l10n.notesNewTitle), findsOneWidget);
    expect(tester.widget<TextField>(titleInput).autofocus, isTrue);
    expect(find.text(l10n.fieldBody), findsOneWidget);
    expect(find.text(l10n.fieldType), findsOneWidget);
    expect(find.textContaining(l10n.fieldTags), findsOneWidget);
    expect(find.text('\u20660 / 80\u2069'), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsNothing);
    await app.close();
  });

  testWidgets('offers the six formatting actions', (tester) async {
    final app = await openForm(tester);

    for (final tooltip in [
      l10n.noteFormatHeading,
      l10n.noteFormatBold,
      l10n.noteFormatItalic,
      l10n.noteFormatBulletList,
      l10n.noteFormatNumberedList,
      l10n.noteFormatLink,
    ]) {
      final size = tester.getSize(find.byTooltip(tooltip));
      expect(size.width, greaterThanOrEqualTo(44), reason: tooltip);
      expect(size.height, greaterThanOrEqualTo(44), reason: tooltip);
    }
    await app.close();
  });

  testWidgets('bold wraps the selected text', (tester) async {
    final app = await openForm(tester);
    final body = find.byType(TextField).at(1);
    await type(tester, body, 'Hello world');
    tester.widget<TextField>(body).controller!.selection = const TextSelection(
      baseOffset: 6,
      extentOffset: 11,
    );

    await app.tap(find.byTooltip(l10n.noteFormatBold));

    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
      'Hello **world**',
    );
    await app.close();
  });

  testWidgets('Preview hides the toolbar and shows the formatted body', (
    tester,
  ) async {
    final app = await openForm(tester);
    await type(tester, find.byType(TextField).at(1), '# Plan');

    await app.tapText(l10n.notesModePreview);

    expect(find.byTooltip(l10n.noteFormatBold), findsNothing);
    expect(find.text('Plan', findRichText: true), findsOneWidget);
    await app.tapText(l10n.notesModeWrite);
    expect(find.byTooltip(l10n.noteFormatBold), findsOneWidget);
    await app.close();
  });

  testWidgets('the link dialog rejects an invalid address', (tester) async {
    final app = await openForm(tester);

    await app.tap(find.byTooltip(l10n.noteFormatLink));
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .first,
      'not a link',
    );
    await app.tapText(l10n.noteLinkInsert);

    expect(find.text(l10n.badLink), findsOneWidget);
    expect(find.text(l10n.noteLinkDialogTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('Back with nothing written saves nothing', (tester) async {
    final app = await openForm(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(app.notes.items, isEmpty);
    expect(find.text(l10n.notesEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('Back with a body saves it under its first line', (tester) async {
    final app = await openForm(tester);
    await type(tester, find.byType(TextField).at(1), '# Weekend plan\nRead');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(app.notes.items.single.title, 'Weekend plan');
    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(find.text('Weekend plan'), findsOneWidget);
    await app.close();
  });

  testWidgets('Save with both empty shows the message and stays', (
    tester,
  ) async {
    final app = await openForm(tester);

    await app.tapText(l10n.save);

    expect(find.text(l10n.noteContentRequired), findsOneWidget);
    expect(find.text(l10n.notesNewTitle), findsOneWidget);
    expect(app.notes.items, isEmpty);
    await app.close();
  });

  testWidgets('Cancel with content asks before discarding', (tester) async {
    final app = await openForm(tester);
    await type(tester, titleInput, 'Keep me');

    await app.tapText(l10n.cancel);
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.keepEditing);
    expect(find.text(l10n.notesNewTitle), findsOneWidget);

    await app.tapText(l10n.cancel);
    await app.tapText(l10n.discard);

    expect(app.notes.items, isEmpty);
    expect(app.noteDrafts.drafts, isEmpty);
    expect(find.text(l10n.notesEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('what is typed is kept as a draft', (tester) async {
    final app = await openForm(tester);

    await type(tester, titleInput, 'Half written');
    await tester.pump();

    expect(app.noteDrafts.drafts[NoteDraft.newDraftKey]?.title, 'Half written');
    await app.close();
  });

  testWidgets('a full device keeps the draft and offers a retry', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      arrange: (app) => app.notes.createFailure = FailureKind.storageFull,
    );
    await type(tester, titleInput, 'Important');

    await app.tapText(l10n.save);

    expect(find.byType(StorageFullBanner), findsOneWidget);
    expect(app.noteDrafts.drafts[NoteDraft.newDraftKey]?.title, 'Important');
    await app.close();
  });
}
