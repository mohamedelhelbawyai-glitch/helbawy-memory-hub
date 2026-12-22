import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/settings/presentation/pages/recently_deleted_page.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/recycle_bin/domain/entities/deleted_entry.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  DeletedEntry deleted(EntryType type, int id, String title) => DeletedEntry(
    ref: EntryRef(type, id),
    title: title,
    deletedAt: DateTime(2026, 12, 5, 9),
  );

  Future<AppHarness> openRecentlyDeleted(
    WidgetTester tester,
    List<DeletedEntry> entries,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.recycleBin.entries.addAll(entries);
    await app.launch();
    await app.tapText(l10n.tabSettings);
    await app.tapText(l10n.recentlyDeletedTitle);
    return app;
  }

  testWidgets('Settings has the "// your data" section with the row', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();

    await app.tapText(l10n.tabSettings);

    expect(find.text(l10n.secData), findsOneWidget);
    expect(find.text(l10n.recentlyDeletedTitle), findsOneWidget);
    expect(find.text(l10n.recentlyDeletedRowHelp), findsOneWidget);
    await app.close();
  });

  testWidgets('the row opens the list and Restore brings an entry back', (
    tester,
  ) async {
    final app = await openRecentlyDeleted(tester, [
      deleted(EntryType.note, 1, 'Idea'),
      deleted(EntryType.goal, 2, 'Read'),
    ]);

    expect(find.byType(RecentlyDeletedPage), findsOneWidget);
    expect(find.text('Idea'), findsOneWidget);
    expect(
      find.text('${l10n.entryTypeGoal} · ${l10n.deletedDaysLeft(30)}'),
      findsOneWidget,
    );

    await app.tap(find.text(l10n.restoreAction).first);
    expect(app.recycleBin.restored, [const EntryRef(EntryType.note, 1)]);
    expect(find.text('Idea'), findsNothing);
    expect(find.text(l10n.restoredToastTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('an empty Recently Deleted explains how it works', (
    tester,
  ) async {
    final app = await openRecentlyDeleted(tester, const []);

    expect(find.text(l10n.recentlyDeletedEmptyTitle), findsOneWidget);
    expect(find.text(l10n.recentlyDeletedEmptyBody), findsOneWidget);
    await app.close();
  });

  testWidgets('Back returns to Settings and the tab bar stays', (tester) async {
    final app = await openRecentlyDeleted(tester, const []);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text(l10n.secData), findsOneWidget);
    expect(find.byType(RecentlyDeletedPage), findsNothing);
    await app.close();
  });
}
