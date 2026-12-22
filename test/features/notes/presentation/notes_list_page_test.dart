import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/domain/entities/note_draft.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/features/notes/presentation/widgets/notes_skeleton.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/note_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> openList(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    await app.tap(find.byType(HomeNotesRow));
    return app;
  }

  testWidgets('heads the list and keeps the tabs', (tester) async {
    final app = await openList(tester);

    expect(find.text(l10n.notesTitle), findsWidgets);
    expect(find.text(l10n.notesTagline), findsOneWidget);
    expect(find.text(l10n.notesAdd), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await app.close();
  });

  testWidgets('no notes shows the empty state', (tester) async {
    final app = await openList(tester);

    expect(find.text(r'$ ls notes/ → 0'), findsOneWidget);
    expect(find.text(l10n.notesEmptyTitle), findsOneWidget);
    expect(find.text(l10n.notesEmptyBody), findsOneWidget);
    await app.close();
  });

  testWidgets('rows are newest first with a preview', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.notes.items.addAll([
        aNote(
          id: 1,
          title: 'Older',
          body: '# Plan\nWrite it',
          updatedAt: DateTime(2026, 12, 1),
        ),
        aNote(
          id: 2,
          title: 'Newer',
          body: '# Plan\nWrite it',
          updatedAt: DateTime(2026, 12, 5),
        ),
      ]),
    );

    expect(find.byType(NoteRow), findsNWidgets(2));
    expect(find.textContaining('Write it'), findsNWidgets(2));
    expect(find.textContaining('#'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Newer')).dy,
      lessThan(tester.getTopLeft(find.text('Older')).dy),
    );
    await app.close();
  });

  testWidgets('a note without body shows no preview', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) =>
          app.notes.items.add(aNote(id: 1, title: 'No Body', body: '')),
    );

    expect(find.byType(NoteRow), findsOneWidget);
    expect(find.textContaining('No Body'), findsOneWidget);
    await app.close();
  });

  testWidgets('shows type and at most two tags with a +N', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.notes.items.add(
        aNote(
          id: 1,
          title: 'Weekend',
          body: '',
          type: NoteType.idea,
          tags: ['a', 'b', 'c', 'd'],
        ),
      ),
    );

    expect(find.text('a'), findsOneWidget);
    expect(find.text('b'), findsOneWidget);
    expect(find.text('c'), findsNothing);
    expect(find.text('+2'), findsOneWidget);
    expect(find.text('Idea'), findsOneWidget);
    await app.close();
  });

  testWidgets('the star toggles without opening the note or reordering', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.notes.items.add(
        aNote(id: 1, title: 'Weekend', body: '', type: NoteType.idea),
      ),
    );

    expect(find.byTooltip(l10n.noteFavoriteAdd), findsOneWidget);
    await app.tap(find.byTooltip(l10n.noteFavoriteAdd));

    expect(find.byTooltip(l10n.noteFavoriteRemove), findsOneWidget);
    expect(find.text(l10n.notesAdd), findsOneWidget);
    expect(app.notes.items.single.isFavorite, isTrue);
    await app.close();
  });

  testWidgets('shows the Unsaved draft banner above the rows', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) {
        app.notes.items.add(aNote());
        app.noteDrafts.drafts[NoteDraft.newDraftKey] = const NoteDraft(
          title: 'Draft',
        );
      },
    );

    expect(find.text(l10n.noteDraftTitle), findsOneWidget);
    expect(find.text(l10n.noteDraftContinue), findsOneWidget);
    final bannerTop = tester.getTopLeft(find.text(l10n.noteDraftTitle)).dy;
    final noteTop = tester.getTopLeft(find.byType(NoteRow)).dy;
    expect(bannerTop, lessThan(noteTop));
    await app.close();
  });

  testWidgets('Discard on the banner asks first', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.noteDrafts.drafts[NoteDraft.newDraftKey] =
          const NoteDraft(title: 'Draft'),
    );

    expect(find.text(l10n.discard), findsOneWidget);
    await app.tap(find.text(l10n.discard));

    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tap(find.text(l10n.discard).last);

    expect(find.text(l10n.noteDraftTitle), findsNothing);
    await app.close();
  });

  testWidgets('an unreadable store shows the error, never the empty state', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    app.notes.isUnreadable = true;
    await app.tap(find.byType(HomeNotesRow));

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text(l10n.notesEmptyTitle), findsNothing);
    await app.close();
  });

  testWidgets('shows placeholders while reading', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    final hold = app.notes.holdReads = Completer<void>();

    await tester.ensureVisible(find.byType(HomeNotesRow));
    await tester.tap(find.byType(HomeNotesRow));
    await app.pumpFrames();

    expect(find.byType(NotesSkeleton), findsOneWidget);
    hold.complete();
    await tester.pumpAndSettle();
    await app.close();
  });
}
