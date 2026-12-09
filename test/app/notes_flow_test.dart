import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/note_fakes.dart';

const _away = Duration(minutes: 2);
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

  Future<void> openNotes(AppHarness app) => app.tap(find.byType(HomeNotesRow));

  Future<void> openEditor(AppHarness app) async {
    await openNotes(app);
    await app.tapText(l10n.notesAdd);
  }

  Finder titleField() => find.byType(TextField).first;

  testWidgets('a note written and left with Back is listed and counted', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openEditor(app);
    await tester.enterText(find.byType(TextField).at(1), 'First thought');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(NoteRow), findsOneWidget);
    expect(find.text('First thought'), findsWidgets);
    expect(find.text(l10n.savedTitle), findsOneWidget);
    await app.dismissSnackBar();

    await app.tap(find.byType(BackButton));
    expect(find.text(l10n.itemCount(1)), findsOneWidget);
    await app.close();
  });

  testWidgets('the draft survives the app lock and returns to the editor', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openEditor(app);
    await tester.enterText(titleField(), 'Half written');
    await tester.pump();

    await app.background(_away);
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.text('Half written'), findsNothing);
    await app.enterPin('1234');

    expect(find.text(l10n.notesNewTitle), findsOneWidget);
    expect(find.text('Half written'), findsOneWidget);
    expect(app.noteDrafts.drafts[NoteDraft.newDraftKey]?.title, 'Half written');
    await app.close();
  });

  testWidgets('after a restart the draft is offered on Notes', (tester) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.noteDrafts.drafts[NoteDraft.newDraftKey] =
          const NoteDraft(title: 'Left behind', body: 'More'),
    );
    await openNotes(app);

    expect(find.text(l10n.noteDraftTitle), findsOneWidget);
    await app.tapText(l10n.noteDraftContinue);

    expect(find.text(l10n.notesNewTitle), findsOneWidget);
    expect(find.text('Left behind'), findsOneWidget);
    await app.close();
  });

  testWidgets('reading shows the formatted body; the star syncs to the list', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.notes.items.add(
        aNote(title: 'Plan', body: '# Goals\nRead **more**'),
      ),
    );
    await openNotes(app);

    await app.tap(find.byType(NoteRow));
    expect(find.textContaining('Goals', findRichText: true), findsOneWidget);
    await app.tap(find.byTooltip(l10n.noteFavoriteAdd));
    expect(find.byTooltip(l10n.noteFavoriteRemove), findsOneWidget);

    await app.tap(find.byType(BackButton));
    expect(find.byTooltip(l10n.noteFavoriteRemove), findsOneWidget);
    expect(find.byType(NoteRow), findsOneWidget);
    await app.close();
  });

  testWidgets('a link in a note opens in the browser and the lock returns', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.notes.items.add(
        aNote(title: 'Docs', body: 'See [Docs](https://example.com/docs)'),
      ),
    );
    await openNotes(app);
    await app.tap(find.byType(NoteRow));

    final span = _spanWithText(tester, 'Docs');
    span.onTap!();
    await tester.pump();
    expect(app.links.opened.single, Uri.parse('https://example.com/docs'));

    await app.background(_away);
    expect(find.text(_lockTitle), findsOneWidget);
    await app.enterPin('1234');
    expect(find.text('Docs'), findsWidgets);
    await app.close();
  });

  testWidgets('an edit is stored, dated, and its draft is cleaned up', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.notes.items.add(
        aNote(id: 1, title: 'Plan', updatedAt: DateTime(2026, 12, 1)),
      ),
    );
    await openNotes(app);
    await app.tap(find.byType(NoteRow));
    await app.tap(find.byTooltip(l10n.editAction));
    await tester.enterText(find.byType(TextField).first, 'Plan v2');
    await tester.pump();
    expect(app.noteDrafts.drafts[NoteDraft.editDraftKey(1)], isNotNull);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(app.notes.items.single.title, 'Plan v2');
    expect(app.notes.items.single.updatedAt, isNot(DateTime(2026, 12, 1)));
    expect(app.noteDrafts.drafts, isEmpty);
    expect(find.text('Plan v2'), findsWidgets);
    await app.close();
  });

  testWidgets('an edit draft survives the lock and returns to the editor', (
    tester,
  ) async {
    final app = await unlocked(
      tester,
      arrange: (app) => app.notes.items.add(aNote(id: 1, title: 'Plan')),
    );
    await openNotes(app);
    await app.tap(find.byType(NoteRow));
    await app.tap(find.byTooltip(l10n.editAction));
    await tester.enterText(find.byType(TextField).first, 'Half edited');
    await tester.pump();

    await app.background(_away);
    expect(find.text(_lockTitle), findsOneWidget);
    await app.enterPin('1234');

    expect(find.text(l10n.notesEditTitle), findsOneWidget);
    expect(find.text('Half edited'), findsOneWidget);
    expect(app.notes.items.single.title, 'Plan');
    await app.close();
  });

  testWidgets('everything works offline: nothing here uses a network', (
    tester,
  ) async {
    final app = await unlocked(tester);
    await openEditor(app);
    await tester.enterText(find.byType(TextField).at(1), 'No network needed');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(app.notes.items.single.body, 'No network needed');
    expect(app.links.opened, isEmpty);
    await app.close();
  });
}

dynamic _spanWithText(WidgetTester tester, String text) {
  final spans = <TextSpan>[];
  for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
    richText.text.visitChildren((span) {
      if (span is TextSpan && span.text == text && span.recognizer != null) {
        spans.add(span);
      }
      return true;
    });
  }
  return spans.single.recognizer;
}
