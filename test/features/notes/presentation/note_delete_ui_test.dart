import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/note_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final deleteButton = find.text(l10n.swipeDelete);

  Future<AppHarness> openList(WidgetTester tester, {int notes = 3}) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    for (var id = 1; id <= notes; id++) {
      app.notes.items.add(
        aNote(id: id, title: 'Note $id', updatedAt: DateTime(2026, 12, id)),
      );
    }
    await app.launch();
    await app.tap(find.byType(HomeNotesRow));
    return app;
  }

  Future<void> longPress(WidgetTester tester, String title) async {
    await tester.longPress(find.text(title));
    await tester.pumpAndSettle();
  }

  testWidgets('swiping reveals only Delete and deletes nothing', (
    tester,
  ) async {
    final app = await openList(tester);
    expect(deleteButton, findsNothing);

    await tester.drag(find.byType(NoteRow).first, const Offset(-200, 0));
    await tester.pumpAndSettle();

    expect(deleteButton, findsOneWidget);
    expect(app.notes.items, hasLength(3));
    await app.close();
  });

  testWidgets('the swipe Delete asks, and Cancel keeps the note', (
    tester,
  ) async {
    final app = await openList(tester);
    await tester.drag(find.byType(NoteRow).first, const Offset(-200, 0));
    await tester.pumpAndSettle();

    await app.tap(deleteButton);
    expect(find.text(l10n.notesDeleteManyTitle(1)), findsOneWidget);
    expect(find.text(l10n.deleteBody), findsOneWidget);
    await app.tapText(l10n.cancel);

    expect(app.notes.items, hasLength(3));
    await app.close();
  });

  testWidgets('a long press starts picking with a count and Delete', (
    tester,
  ) async {
    final app = await openList(tester);

    await longPress(tester, 'Note 3');

    expect(find.text(l10n.notesSelectedCount(1)), findsOneWidget);
    expect(find.byTooltip(l10n.notesExitSelection), findsOneWidget);
    expect(find.byTooltip(l10n.deleteAction), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(3));
    await app.close();
  });

  testWidgets('while picking, Add note, stars and swipes are off', (
    tester,
  ) async {
    final app = await openList(tester);
    await longPress(tester, 'Note 3');

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.byTooltip(l10n.noteFavoriteAdd), findsNothing);
    await tester.drag(find.byType(NoteRow).first, const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(deleteButton, findsNothing);
    await app.close();
  });

  testWidgets('tapping rows picks and unpicks; the last one ends picking', (
    tester,
  ) async {
    final app = await openList(tester);
    await longPress(tester, 'Note 3');

    await app.tapText('Note 2');
    expect(find.text(l10n.notesSelectedCount(2)), findsOneWidget);
    await app.tapText('Note 2');
    await app.tapText('Note 3');

    expect(find.byType(Checkbox), findsNothing);
    expect(find.text(l10n.notesTitle), findsWidgets);
    await app.close();
  });

  testWidgets('Cancel on the batch dialog keeps the selection', (tester) async {
    final app = await openList(tester);
    await longPress(tester, 'Note 3');
    await app.tapText('Note 2');

    await app.tap(find.byTooltip(l10n.deleteAction));
    expect(find.text(l10n.notesDeleteManyTitle(2)), findsOneWidget);
    await app.tapText(l10n.cancel);

    expect(find.text(l10n.notesSelectedCount(2)), findsOneWidget);
    expect(app.notes.items, hasLength(3));
    await app.close();
  });

  testWidgets('Back ends picking before leaving the list', (tester) async {
    final app = await openList(tester);
    await longPress(tester, 'Note 3');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(NoteRow), findsNWidgets(3));
    expect(find.byType(HomeNotesRow), findsNothing);
    await app.close();
  });

  testWidgets('deleting the last note shows the empty state', (tester) async {
    final app = await openList(tester, notes: 1);
    await longPress(tester, 'Note 1');

    await app.tap(find.byTooltip(l10n.deleteAction));
    await app.tapText(l10n.deleteConfirm);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.notesEmptyTitle), findsOneWidget);
    expect(find.text(l10n.notesAdd), findsOneWidget);
    await app.close();
  });
}
