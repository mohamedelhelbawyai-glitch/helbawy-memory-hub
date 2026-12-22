import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/features/search/presentation/pages/tag_results_page.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/goal_overview/presentation/widgets/goal_summary_row.dart';
import 'package:my_hub/shared/widgets/tag_pill.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/goal_fakes.dart';
import '../support/note_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  IndexedEntry indexed(
    EntryType type,
    int id,
    String title,
    List<String> tags,
  ) => IndexedEntry(
    ref: EntryRef(type, id),
    title: title,
    preview: '',
    tags: tags,
    isFavorite: false,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  Future<AppHarness> launch(WidgetTester tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.goals.items.add(aGoal(tags: ['work']));
    app.notes.items.add(aNote(tags: ['work']));
    app.entryCatalog.entries.addAll([
      indexed(EntryType.goal, 1, 'Read 24 books', ['work']),
      indexed(EntryType.note, 1, 'Ideas for the weekend', ['work']),
    ]);
    await app.launch();
    return app;
  }

  testWidgets('a tag on a goal row shows every entry with that tag', (
    tester,
  ) async {
    final app = await launch(tester);
    await app.tap(find.byType(HomeGoalsRow));

    await app.tap(
      find.descendant(
        of: find.byType(GoalSummaryRow),
        matching: find.byType(TagPill),
      ),
    );

    expect(find.byType(TagResultsPage), findsOneWidget);
    expect(find.text('#work'), findsOneWidget);
    expect(find.text('${l10n.notesTitle} · 1'), findsOneWidget);
    expect(find.text('${l10n.goalsTitle} · 1'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(TagResultsPage), findsNothing);
    expect(find.byType(GoalSummaryRow), findsOneWidget);
    await app.close();
  });

  testWidgets('a tag on a note row opens the same results', (tester) async {
    final app = await launch(tester);
    await app.tap(find.byType(HomeNotesRow));

    await app.tap(
      find.descendant(of: find.byType(NoteRow), matching: find.byType(TagPill)),
    );

    expect(find.byType(TagResultsPage), findsOneWidget);
    expect(find.text('${l10n.goalsTitle} · 1'), findsOneWidget);
    await app.close();
  });

  testWidgets('a tag nobody uses any more shows "No matches"', (tester) async {
    final app = await launch(tester);
    await app.tap(find.byType(HomeNotesRow));
    app.entryCatalog.entries.clear();

    await app.tap(
      find.descendant(of: find.byType(NoteRow), matching: find.byType(TagPill)),
    );

    expect(find.text('No matches'), findsOneWidget);
    expect(find.text('Try a different word.'), findsOneWidget);
    await app.close();
  });
}
