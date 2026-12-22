import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> openForm(
    WidgetTester tester,
    Type homeRow,
    String addLabel,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.entryCatalog.entries.add(
      IndexedEntry(
        ref: const EntryRef(EntryType.note, 1),
        title: 'A note',
        preview: '',
        tags: const ['Work', 'books'],
        isFavorite: false,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    );
    await app.launch();
    await app.tap(find.byType(homeRow));
    await app.tapText(addLabel);
    return app;
  }

  Future<void> expectSuggestsAndReuses(WidgetTester tester) async {
    final field = find.descendant(
      of: find.byType(TagEditor),
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, 'wo');
    await tester.pump();
    expect(find.widgetWithText(ActionChip, 'Work'), findsOneWidget);

    await tester.tap(find.widgetWithText(ActionChip, 'Work'));
    await tester.pump();

    expect(
      find.descendant(of: find.byType(TagEditor), matching: find.text('Work')),
      findsOneWidget,
    );
    expect(find.widgetWithText(ActionChip, 'Work'), findsNothing);
  }

  testWidgets('the goal form suggests tags used by other types', (
    tester,
  ) async {
    final app = await openForm(tester, HomeGoalsRow, l10n.goalsAdd);

    await expectSuggestsAndReuses(tester);
    await app.close();
  });

  testWidgets('the note form suggests tags used by other types', (
    tester,
  ) async {
    final app = await openForm(tester, HomeNotesRow, l10n.notesAdd);

    await expectSuggestsAndReuses(tester);
    await app.close();
  });

  testWidgets('the certificate form suggests tags used by other types', (
    tester,
  ) async {
    final app = await openForm(tester, HomeCertificatesRow, l10n.certAdd);

    await expectSuggestsAndReuses(tester);
    await app.close();
  });
}
