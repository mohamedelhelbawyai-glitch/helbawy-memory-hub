import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_search_row.dart';
import 'package:my_hub/features/search/presentation/pages/search_page.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('Home opens Search, which finds entries and goes back', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.entryCatalog.entries.add(
      IndexedEntry(
        ref: const EntryRef(EntryType.note, 1),
        title: 'Weekend plan',
        preview: '',
        tags: const [],
        isFavorite: false,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
    await app.launch();
    expect(find.text(l10n.searchEntryRow), findsOneWidget);

    await app.tap(find.byType(HomeSearchRow));
    expect(find.byType(SearchPage), findsOneWidget);
    expect(find.text(l10n.searchHintTitle), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'week');
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.searchGroupHeader(l10n.notesTitle, 1)),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsNothing);
    expect(find.byType(HomeSearchRow), findsOneWidget);
    await app.close();
  });
}
