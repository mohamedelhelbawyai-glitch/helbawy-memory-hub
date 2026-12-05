import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/shimmer_container.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../support/app_harness.dart';
import '../../support/certificate_fakes.dart';
import '../../support/fakes.dart';

void main() {
  for (final language in ['en', 'ar']) {
    final l10n = lookupAppLocalizations(Locale(language));

    Future<AppHarness> launch(WidgetTester tester, int certificates) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      seedFinishedOwner();
      final app = AppHarness(tester);
      app.certificates.items.addAll([
        for (var id = 1; id <= certificates; id++) aCertificate(id: id),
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
      testWidgets('the row counts $count ($language)', (tester) async {
        final app = await launch(tester, count);

        expect(find.text(l10n.certTitle), findsOneWidget);
        expect(find.text(text[language]!), findsOneWidget);
        expect(
          find.text(l10n.homeEmptyTitle),
          count == 0 ? findsOneWidget : findsNothing,
        );
        expect(find.text(l10n.tagline), findsOneWidget);
        await app.close();
      });
    }

    testWidgets('the empty state sits above the row ($language)', (
      tester,
    ) async {
      final app = await launch(tester, 0);

      expect(
        tester.getBottomLeft(find.text(l10n.homeEmptyBody)).dy,
        lessThan(tester.getTopLeft(find.byType(HomeCertificatesRow)).dy),
      );
      final chevron = tester.widget<SvgPicture>(
        find
            .descendant(
              of: find.byType(ListTile),
              matching: find.byType(SvgPicture),
            )
            .last,
      );
      expect(chevron.matchTextDirection, isTrue);
      await app.close();
    });
  }

  testWidgets('keeps Lock now above the certificates', (tester) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');

    expect(find.byTooltip('Lock now'), findsOneWidget);
    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    await app.close();
  });

  testWidgets('shows a placeholder while the count is read', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    final hold = app.certificates.holdReads = Completer<void>();
    // A shimmer never settles, so the frames are pumped by hand.
    await app.launchWithoutSettling();

    expect(find.byType(ShimmerContainer), findsOneWidget);
    expect(find.byType(HomeCertificatesRow), findsNothing);
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.byType(HomeCertificatesRow), findsOneWidget);
    await app.close();
  });

  testWidgets('a count that cannot be read offers retry and reset', (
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
    await app.close();
  });
}
