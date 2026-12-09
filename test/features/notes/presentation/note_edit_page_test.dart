import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/item_gone.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/note_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> openNote(WidgetTester tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.notes.items.add(
      aNote(
        id: 1,
        title: 'Plan',
        body: 'Plain words [Docs](https://example.com)',
        updatedAt: DateTime(2026, 12, 1),
      ),
    );
    await app.launch();
    await app.tap(find.byType(HomeNotesRow));
    await app.tap(find.byType(NoteRow));
    return app;
  }

  Future<void> openEditor(AppHarness app) =>
      app.tap(find.byTooltip(l10n.editAction));

  Finder titleField() => find.byType(TextField).first;
  Finder bodyField() => find.byType(TextField).at(1);

  testWidgets('the Edit button opens the note with its values', (tester) async {
    final app = await openNote(tester);

    await openEditor(app);

    expect(find.text(l10n.notesEditTitle), findsOneWidget);
    expect(find.text(l10n.saveChanges), findsOneWidget);
    expect(find.text(l10n.cancel), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Plan'), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping body text opens the editor in Body', (tester) async {
    final app = await openNote(tester);

    await app.tap(find.textContaining('Plain words', findRichText: true));

    expect(find.text(l10n.notesEditTitle), findsOneWidget);
    expect(tester.widget<TextField>(bodyField()).autofocus, isTrue);
    expect(tester.widget<TextField>(titleField()).autofocus, isFalse);
    await app.close();
  });

  testWidgets('Back stores the changes and sets the Updated date', (
    tester,
  ) async {
    final app = await openNote(tester);
    await openEditor(app);
    await tester.enterText(bodyField(), 'Rewritten');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(app.notes.items.single.body, 'Rewritten');
    expect(app.notes.items.single.updatedAt, isNot(DateTime(2026, 12, 1)));
    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(find.textContaining('Rewritten', findRichText: true), findsWidgets);
    await app.close();
  });

  testWidgets('Back without changes leaves the note and its date alone', (
    tester,
  ) async {
    final app = await openNote(tester);
    await openEditor(app);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(app.notes.items.single.updatedAt, DateTime(2026, 12, 1));
    expect(find.text(l10n.savedTitle), findsNothing);
    await app.close();
  });

  testWidgets('Cancel asks to Discard or Keep editing when changed', (
    tester,
  ) async {
    final app = await openNote(tester);
    await openEditor(app);
    await tester.enterText(titleField(), 'Changed');
    await tester.pump();

    await app.tapText(l10n.cancel);
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.keepEditing);
    expect(find.text(l10n.notesEditTitle), findsOneWidget);

    await app.tapText(l10n.cancel);
    await app.tapText(l10n.discard);

    expect(app.notes.items.single.title, 'Plan');
    expect(app.noteDrafts.drafts, isEmpty);
    expect(find.text(l10n.notesEditTitle), findsNothing);
    await app.close();
  });

  testWidgets('Cancel without changes closes at once', (tester) async {
    final app = await openNote(tester);
    await openEditor(app);

    await app.tapText(l10n.cancel);

    expect(find.text(l10n.discardTitle), findsNothing);
    expect(find.text(l10n.notesEditTitle), findsNothing);
    await app.close();
  });

  testWidgets('clearing title and body is refused', (tester) async {
    final app = await openNote(tester);
    await openEditor(app);
    await tester.enterText(titleField(), '');
    await tester.enterText(bodyField(), '');
    await tester.pump();

    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.noteContentRequired), findsOneWidget);
    expect(find.text(l10n.notesEditTitle), findsOneWidget);
    expect(app.notes.items.single.title, 'Plan');
    await app.close();
  });

  testWidgets('the edit draft is kept while typing', (tester) async {
    final app = await openNote(tester);
    await openEditor(app);

    await tester.enterText(titleField(), 'Half edited');
    await tester.pump();

    expect(
      app.noteDrafts.drafts[NoteDraft.editDraftKey(1)]?.title,
      'Half edited',
    );
    await app.close();
  });

  testWidgets('a note deleted while editing is gone', (tester) async {
    final app = await openNote(tester);
    await openEditor(app);
    await tester.enterText(bodyField(), 'Changed');
    await tester.pump();
    app.notes.items.clear();

    await app.tapText(l10n.saveChanges);

    expect(find.byType(ItemGone), findsOneWidget);
    await app.close();
  });

  testWidgets('Continue on the banner opens the edit draft', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.notes.items.add(aNote(id: 1, title: 'Plan'));
    app.noteDrafts.drafts[NoteDraft.editDraftKey(1)] = const NoteDraft(
      noteId: 1,
      title: 'Half edited',
    );
    await app.launch();
    await app.tap(find.byType(HomeNotesRow));

    await app.tapText(l10n.noteDraftContinue);

    expect(find.text(l10n.notesEditTitle), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Half edited'), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping a link opens it and never the editor', (tester) async {
    final app = await openNote(tester);

    await tester.tapOnText(find.textRange.ofSubstring('Docs'));
    await tester.pumpAndSettle();

    expect(app.links.opened.single, Uri.parse('https://example.com'));
    expect(find.text(l10n.notesEditTitle), findsNothing);
    await app.close();
  });
}
