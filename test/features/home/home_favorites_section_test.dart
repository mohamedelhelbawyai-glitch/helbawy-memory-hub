import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/goals/presentation/pages/goal_detail_page.dart';
import 'package:my_hub/features/home/presentation/widgets/home_favorites_section.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/goal_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  IndexedEntry favorite(EntryType type, int id, String title, int day) =>
      IndexedEntry(
        ref: EntryRef(type, id),
        title: title,
        preview: '',
        tags: const [],
        isFavorite: true,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026, 1, day),
      );

  Future<AppHarness> launch(
    WidgetTester tester,
    List<IndexedEntry> entries,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.entryCatalog.entries.addAll(entries);
    await app.launch();
    return app;
  }

  testWidgets('with no favorites it says how to add one', (tester) async {
    final app = await launch(tester, const []);

    expect(find.text('// ${l10n.favoritesTitle}'), findsOneWidget);
    expect(find.text(l10n.favoritesEmpty), findsOneWidget);
    await app.close();
  });

  testWidgets('shows starred entries of every type, newest first, with type', (
    tester,
  ) async {
    final app = await launch(tester, [
      favorite(EntryType.certificate, 1, 'Cloud practitioner', 1),
      favorite(EntryType.note, 2, 'Weekend ideas', 3),
      favorite(EntryType.goal, 3, 'Read 24 books', 2),
    ]);

    final titles = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(HomeFavoritesSection),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data ?? text.textSpan?.toPlainText())
        .whereType<String>()
        .toList();

    expect(
      titles.indexOf('Weekend ideas'),
      lessThan(titles.indexOf('Read 24 books')),
    );
    expect(
      titles.indexOf('Read 24 books'),
      lessThan(titles.indexOf('Cloud practitioner')),
    );
    expect(find.text(l10n.entryTypeNote), findsOneWidget);
    expect(find.text(l10n.entryTypeGoal), findsOneWidget);
    expect(find.text(l10n.entryTypeCertificate), findsOneWidget);
    expect(find.text(l10n.favoritesEmpty), findsNothing);
    await app.close();
  });

  testWidgets('shows at most 4', (tester) async {
    final app = await launch(tester, [
      for (var id = 1; id <= 6; id++)
        favorite(EntryType.note, id, 'Note $id', id),
    ]);

    expect(find.text('Note 6'), findsOneWidget);
    expect(find.text('Note 3'), findsOneWidget);
    expect(find.text('Note 2'), findsNothing);
    await app.close();
  });

  testWidgets('a star set elsewhere appears and an unstar disappears', (
    tester,
  ) async {
    final app = await launch(tester, const []);

    app.entryCatalog.entries.add(favorite(EntryType.note, 1, 'Fresh', 1));
    app.entryCatalog.notifyChanged();
    await tester.pumpAndSettle();
    expect(find.text('Fresh'), findsOneWidget);

    app.entryCatalog.entries.clear();
    app.entryCatalog.notifyChanged();
    await tester.pumpAndSettle();

    expect(find.text('Fresh'), findsNothing);
    expect(find.text(l10n.favoritesEmpty), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping a favorite opens it and Back returns to Home', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.goals.items.add(aGoal(id: 3));
    app.entryCatalog.entries.add(
      favorite(EntryType.goal, 3, 'Read 24 books', 1),
    );
    await app.launch();

    await app.tap(
      find.descendant(
        of: find.byType(HomeFavoritesSection),
        matching: find.text('Read 24 books', findRichText: true),
      ),
    );

    expect(find.byType(GoalDetailPage), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeFavoritesSection), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable index hides the section, not the page', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.entryCatalog.isUnreadable = true;
    await app.launch();

    expect(find.text('// ${l10n.favoritesTitle}'), findsNothing);
    await app.close();
  });
}
