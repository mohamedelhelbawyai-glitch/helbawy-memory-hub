import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/note_fakes.dart';

const _lockTitle = 'Enter your PIN';
const _away = Duration(minutes: 2);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final undo = find.widgetWithText(TextButton, l10n.undo);

  Future<AppHarness> launch(WidgetTester tester, {String? pin}) async {
    seedFinishedOwner(pin: pin);
    final app = AppHarness(tester);
    app.notes.items.addAll([
      aNote(id: 1, title: 'Alpha', updatedAt: DateTime(2026, 12, 3)),
      aNote(id: 2, title: 'Beta', updatedAt: DateTime(2026, 12, 2)),
      aNote(id: 3, title: 'Gamma', updatedAt: DateTime(2026, 12, 1)),
    ]);
    await app.launch();
    if (pin != null) await app.enterPin(pin);
    return app;
  }

  /// The running-out line never lets the tree settle before it ends.
  Future<void> frames(AppHarness app) async {
    for (var frame = 0; frame < 6; frame++) {
      await app.tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(AppHarness app, Finder finder) async {
    await app.tester.ensureVisible(finder);
    await app.tester.pump();
    await app.tester.tap(finder);
    await frames(app);
  }

  Future<void> pass(AppHarness app, Duration duration) async {
    app.clock.advance(duration);
    await app.tester.pump(duration);
    await frames(app);
  }

  Future<void> openNotes(AppHarness app) async {
    await app.tap(find.byType(HomeNotesRow));
  }

  Future<void> longPress(AppHarness app, String title) async {
    await app.tester.longPress(find.text(title));
    await frames(app);
  }

  Future<void> deleteAlphaFromReading(AppHarness app) async {
    await openNotes(app);
    await app.tap(find.text('Alpha'));
    await app.tap(find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  testWidgets('deleting from Reading offers Undo for five seconds', (
    tester,
  ) async {
    final app = await launch(tester);

    await deleteAlphaFromReading(app);

    expect(find.text('Alpha'), findsNothing);
    expect(find.text(l10n.notesDeletedManyMessage(1)), findsOneWidget);
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 4));
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 2));
    expect(undo, findsNothing);
    expect(app.notes.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('Undo restores the note and stays on the list', (tester) async {
    final app = await launch(tester);
    await deleteAlphaFromReading(app);

    await tap(app, undo);

    expect(find.text('Alpha'), findsOneWidget);
    expect(find.byType(NoteRow), findsNWidgets(3));
    expect(app.notes.deleted, isEmpty);
    await app.close();
  });

  testWidgets('one confirmation deletes every selected note, one Undo', (
    tester,
  ) async {
    final app = await launch(tester);
    await openNotes(app);
    await longPress(app, 'Alpha');
    await tap(app, find.text('Beta'));
    expect(find.text(l10n.notesSelectedCount(2)), findsOneWidget);

    await tap(app, find.byTooltip(l10n.deleteAction));
    expect(find.text(l10n.notesDeleteManyTitle(2)), findsOneWidget);
    await tap(app, find.text(l10n.deleteConfirm));

    expect(find.byType(NoteRow), findsOneWidget);
    expect(find.text(l10n.notesSelectedCount(2)), findsNothing);
    expect(find.text(l10n.notesDeletedManyMessage(2)), findsOneWidget);

    await tap(app, undo);
    expect(find.byType(NoteRow), findsNWidgets(3));
    expect(app.notes.deleted, isEmpty);
    await app.close();
  });

  testWidgets('Undo returns the count on Home without leaving it', (
    tester,
  ) async {
    final app = await launch(tester);
    await openNotes(app);
    await longPress(app, 'Alpha');
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
    await tap(app, find.byType(BackButton));
    expect(find.text(l10n.itemCount(2)), findsOneWidget);

    await tap(app, undo);

    expect(find.byType(HomeNotesRow), findsOneWidget);
    expect(find.text(l10n.itemCount(3)), findsOneWidget);
    await app.close();
  });

  testWidgets('a newer delete replaces the earlier Undo', (tester) async {
    final app = await launch(tester);
    await openNotes(app);
    await longPress(app, 'Alpha');
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
    await longPress(app, 'Beta');
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));

    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);

    expect(app.notes.deleted.keys, [1]);
    expect(find.text('Beta'), findsOneWidget);
    await app.close();
  });

  testWidgets('a failed Undo says so and offers it again', (tester) async {
    final app = await launch(tester);
    await deleteAlphaFromReading(app);
    app.notes.restoreFailure = FailureKind.saveFailed;

    await tap(app, undo);

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('the five seconds run out behind the lock', (tester) async {
    final app = await launch(tester, pin: '1234');
    await deleteAlphaFromReading(app);

    await app.background(_away);
    expect(find.text(_lockTitle), findsOneWidget);
    expect(undo, findsNothing);
    await app.enterPin('1234');

    expect(undo, findsNothing);
    expect(app.notes.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('deleting a note drops its edit draft', (tester) async {
    final app = await launch(tester);
    app.noteDrafts.drafts[NoteDraft.editDraftKey(1)] = const NoteDraft(
      noteId: 1,
      title: 'Half edited',
    );
    await app.launch();

    await deleteAlphaFromReading(app);

    expect(app.noteDrafts.drafts, isEmpty);
    await app.close();
  });

  testWidgets('Reset from a load error erases notes, drafts and Undo', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteAlphaFromReading(app);
    app.noteDrafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(title: 'x');
    app.notes
      ..isUnreadable = true
      ..notifyChanged();
    await app.pumpFrames();
    await tap(app, find.byType(BackButton));
    expect(find.byType(StoredDataError), findsOneWidget);

    await tap(app, find.text(l10n.resetApp));
    await tap(app, find.text(l10n.resetConfirm));

    expect(app.notes.items, isEmpty);
    expect(app.notes.deleted, isEmpty);
    expect(app.noteDrafts.drafts, isEmpty);
    expect(undo, findsNothing);
    await app.close();
  });
}
