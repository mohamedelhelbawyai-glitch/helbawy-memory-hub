import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/list_query/presentation/widgets/list_no_matches.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/fakes.dart';
import '../support/note_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Finder titleOnRow(Type row, String title) =>
      find.descendant(of: find.byType(row), matching: find.text(title));

  Future<void> openFilter(AppHarness app) =>
      app.tap(find.textContaining(l10n.listFilterSort));

  group('Certificates list', () {
    Future<AppHarness> openList(WidgetTester tester) async {
      seedFinishedOwner();
      final app = AppHarness(tester);
      app.certificates.items.addAll([
        aCertificate(
          id: 1,
          title: 'Cloud practitioner',
          issuer: 'Example Academy',
          expiryDate: DateTime(2027, 6, 1),
          tags: const ['aws'],
        ),
        aCertificate(
          id: 2,
          title: 'Safety basics',
          issuer: 'Safe Corp',
          expiryDate: DateTime(2026, 1, 1),
        ),
        aCertificate(id: 3, title: 'Degree', issuer: 'University'),
      ]);
      await app.launch();
      await app.tap(find.byType(HomeCertificatesRow));
      return app;
    }

    testWidgets('shows search and Filter and sort when there are entries', (
      tester,
    ) async {
      final app = await openList(tester);

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text(l10n.listFilterSort), findsOneWidget);
      expect(find.byType(CertificateRow), findsNWidgets(3));
      await app.close();
    });

    testWidgets('shows neither when the list is empty', (tester) async {
      seedFinishedOwner();
      final app = AppHarness(tester);
      await app.launch();
      await app.tap(find.byType(HomeCertificatesRow));

      expect(find.byType(TextField), findsNothing);
      expect(find.text(l10n.listFilterSort), findsNothing);
      await app.close();
    });

    testWidgets('search narrows by title, issuer or tag', (tester) async {
      final app = await openList(tester);

      await tester.enterText(find.byType(TextField), 'academy');
      await tester.pumpAndSettle();
      expect(find.byType(CertificateRow), findsOneWidget);
      expect(titleOnRow(CertificateRow, 'Cloud practitioner'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'AWS');
      await tester.pumpAndSettle();
      expect(find.byType(CertificateRow), findsOneWidget);
      await app.close();
    });

    testWidgets('no match says so, and Clear all brings everything back', (
      tester,
    ) async {
      final app = await openList(tester);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byType(ListNoMatches), findsOneWidget);
      expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);

      await app.tap(find.widgetWithText(OutlinedButton, l10n.listClearAll));

      expect(find.byType(CertificateRow), findsNWidgets(3));
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      await app.close();
    });

    testWidgets('the Status filter keeps expired certificates, with a chip', (
      tester,
    ) async {
      final app = await openList(tester);
      await openFilter(app);

      await app.tap(find.widgetWithText(FilterChip, l10n.statusExpired));
      await app.tapText(l10n.listShowCount(1));

      expect(find.byType(CertificateRow), findsOneWidget);
      expect(titleOnRow(CertificateRow, 'Safety basics'), findsOneWidget);
      expect(
        find.widgetWithText(InputChip, l10n.statusExpired),
        findsOneWidget,
      );
      expect(find.text(l10n.listFilterSortCount(1)), findsOneWidget);

      await app.tap(find.widgetWithText(TextButton, l10n.listClearAll));
      expect(find.byType(CertificateRow), findsNWidgets(3));
      expect(find.byType(InputChip), findsNothing);
      await app.close();
    });

    testWidgets('sorting by title descending reorders and shows a chip', (
      tester,
    ) async {
      final app = await openList(tester);
      await openFilter(app);

      await app.tapText(l10n.sortFieldTitle);
      await app.tapText(l10n.sortDescending);
      await app.tap(find.textContaining('Show'));

      final tops = [
        for (final title in ['Safety basics', 'Degree', 'Cloud practitioner'])
          tester.getTopLeft(titleOnRow(CertificateRow, title)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(
        find.widgetWithText(
          InputChip,
          l10n.listSortChip('${l10n.sortFieldTitle} · ${l10n.sortDescending}'),
        ),
        findsOneWidget,
      );
      await app.close();
    });

    testWidgets('the chosen sort is kept after the app restarts', (
      tester,
    ) async {
      final app = await openList(tester);
      await openFilter(app);
      await app.tapText(l10n.sortFieldTitle);
      await app.tapText(l10n.sortDescending);
      await app.tap(find.textContaining('Show'));

      await app.launch();
      await app.tap(find.byType(HomeCertificatesRow));

      expect(
        find.widgetWithText(
          InputChip,
          l10n.listSortChip('${l10n.sortFieldTitle} · ${l10n.sortDescending}'),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '',
      );
      await app.close();
    });
  });

  group('Notes list', () {
    Future<AppHarness> openList(WidgetTester tester) async {
      seedFinishedOwner();
      final app = AppHarness(tester);
      app.notes.items.addAll([
        aNote(
          id: 1,
          title: 'Weekend ideas',
          body: 'Go hiking',
          type: NoteType.idea,
          tags: const ['plans'],
        ),
        aNote(
          id: 2,
          title: 'Budget',
          body: 'Review numbers',
          type: NoteType.work,
          tags: const ['money'],
        ),
        aNote(id: 3, title: 'Alpha', type: NoteType.personal),
      ]);
      await app.launch();
      await app.tap(find.byType(HomeNotesRow));
      return app;
    }

    testWidgets('search finds text in the note body', (tester) async {
      final app = await openList(tester);

      await tester.enterText(find.byType(TextField), 'hiking');
      await tester.pumpAndSettle();

      expect(find.byType(NoteRow), findsOneWidget);
      expect(titleOnRow(NoteRow, 'Weekend ideas'), findsOneWidget);
      await app.close();
    });

    testWidgets('the Type filter keeps one type and shows a chip', (
      tester,
    ) async {
      final app = await openList(tester);
      await openFilter(app);

      expect(find.text('// ${l10n.filterGroupType}'), findsOneWidget);
      await app.tap(find.widgetWithText(FilterChip, l10n.noteTypeWork));
      await app.tapText(l10n.listShowCount(1));

      expect(find.byType(NoteRow), findsOneWidget);
      expect(titleOnRow(NoteRow, 'Budget'), findsOneWidget);
      expect(find.widgetWithText(InputChip, l10n.noteTypeWork), findsOneWidget);
      await app.close();
    });

    testWidgets('offers title, created and updated but no date field', (
      tester,
    ) async {
      final app = await openList(tester);
      await openFilter(app);

      expect(find.text(l10n.sortFieldTitle), findsOneWidget);
      expect(find.text(l10n.sortFieldCreated), findsOneWidget);
      expect(find.text(l10n.sortFieldUpdated), findsOneWidget);
      expect(find.text(l10n.sortFieldExpiry), findsNothing);
      expect(find.text(l10n.fieldTargetDate), findsNothing);
      await app.close();
    });

    testWidgets('no match says so, and the sort is kept after a restart', (
      tester,
    ) async {
      final app = await openList(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byType(ListNoMatches), findsOneWidget);
      await app.tap(find.widgetWithText(OutlinedButton, l10n.listClearAll));

      await openFilter(app);
      await app.tapText(l10n.sortFieldTitle);
      await app.tap(find.textContaining('Show'));
      await app.launch();
      await app.tap(find.byType(HomeNotesRow));

      expect(
        find.widgetWithText(
          InputChip,
          l10n.listSortChip('${l10n.sortFieldTitle} · ${l10n.sortAscending}'),
        ),
        findsOneWidget,
      );
      await app.close();
    });
  });
}
