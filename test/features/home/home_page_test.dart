import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/shimmer_container.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../support/app_harness.dart';
import '../../support/certificate_fakes.dart';
import '../../support/fakes.dart';
import '../../support/note_fakes.dart';

void main() {
  for (final language in ['en', 'ar']) {
    final l10n = lookupAppLocalizations(Locale(language));

    Future<AppHarness> launch(
      WidgetTester tester, {
      int certificates = 0,
      int notes = 0,
    }) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      seedFinishedOwner();
      final app = AppHarness(tester);
      app.certificates.items.addAll([
        for (var id = 1; id <= certificates; id++) aCertificate(id: id),
      ]);
      app.notes.items.addAll([
        for (var id = 1; id <= notes; id++) aNote(id: id),
      ]);
      await app.launch();
      return app;
    }

    for (final (count, text) in [
      (0, {'en': 'No items yet', 'ar': 'لا عناصر'}),
      (1, {'en': '1 item', 'ar': 'عنصر واحد'}),
      (2, {'en': '2 items', 'ar': 'عنصران'}),
      (3, {'en': '3 items', 'ar': '3 عناصر'}),
      (11, {'en': '11 items', 'ar': '11 عنصرًا'}),
    ]) {
      testWidgets('the rows count $count ($language)', (tester) async {
        final app = await launch(tester, certificates: count, notes: count);

        expect(find.text(l10n.certTitle), findsOneWidget);
        expect(find.text(l10n.notesTitle), findsOneWidget);
        expect(find.text(text[language]!), findsNWidgets(2));
        expect(
          find.text(l10n.homeEmptyTitle),
          count == 0 ? findsOneWidget : findsNothing,
        );
        expect(find.text(l10n.tagline), findsOneWidget);
        await app.close();
      });
    }

    testWidgets(
      'the empty state sits above Certificates then Notes ($language)',
      (tester) async {
        final app = await launch(tester);

        expect(
          tester.getBottomLeft(find.text(l10n.homeEmptyBody)).dy,
          lessThan(tester.getTopLeft(find.byType(HomeCertificatesRow)).dy),
        );
        expect(
          tester.getBottomLeft(find.byType(HomeCertificatesRow)).dy,
          lessThan(tester.getTopLeft(find.byType(HomeNotesRow)).dy),
        );
        for (final row in [HomeCertificatesRow, HomeNotesRow]) {
          final chevron = tester.widget<SvgPicture>(
            find
                .descendant(
                  of: find.byType(row),
                  matching: find.byType(SvgPicture),
                )
                .last,
          );
          expect(chevron.matchTextDirection, isTrue);
        }
        await app.close();
      },
    );
  }

  testWidgets('hides Nothing here yet when only Notes has items', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..notes.items.add(aNote());
    await app.launch();

    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('No items yet'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
    await app.close();
  });

  testWidgets('hides Nothing here yet when only Certificates has items', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..certificates.items.add(aCertificate());
    await app.launch();

    expect(find.text('Nothing here yet'), findsNothing);
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('No items yet'), findsOneWidget);
    await app.close();
  });

  testWidgets('keeps Lock now above the areas', (tester) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');

    expect(find.byTooltip('Lock now'), findsOneWidget);
    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    await app.close();
  });

  testWidgets('shows placeholders while either count is read', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    final holdCerts = app.certificates.holdReads = Completer<void>();
    final holdNotes = app.notes.holdReads = Completer<void>();
    // A shimmer never settles, so the frames are pumped by hand.
    await app.launchWithoutSettling();

    expect(find.byType(ShimmerContainer), findsNWidgets(2));
    expect(find.byType(HomeCertificatesRow), findsNothing);
    expect(find.byType(HomeNotesRow), findsNothing);

    holdCerts.complete();
    await app.pumpFrames();
    expect(find.byType(ShimmerContainer), findsNWidgets(2));
    expect(find.byType(HomeNotesRow), findsNothing);

    holdNotes.complete();
    await tester.pumpAndSettle();
    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable certificate count offers one retry and reset', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..certificates.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text('Nothing here yet'), findsNothing);
    app.certificates.isUnreadable = false;
    await app.tapText('Try again');

    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    await app.close();
  });

  testWidgets('an unreadable notes count offers one retry and reset', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..notes.isUnreadable = true;
    await app.launch();

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text('Nothing here yet'), findsNothing);
    app.notes.isUnreadable = false;
    await app.tapText('Try again');

    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    expect(find.byType(HomeNotesRow), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping Notes opens /notes', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();

    await app.tap(find.byType(HomeNotesRow));

    expect(find.text(r'$ ls notes/'), findsOneWidget);
    await app.close();
  });
}
