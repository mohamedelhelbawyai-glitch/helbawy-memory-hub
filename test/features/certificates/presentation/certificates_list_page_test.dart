import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_file_tile.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificates_skeleton.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../../support/app_harness.dart';
import '../../../support/certificate_fakes.dart';
import '../../../support/fakes.dart';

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
    await app.tap(find.byType(HomeCertificatesRow));
    return app;
  }

  testWidgets('heads the list and keeps the tabs', (tester) async {
    final app = await openList(tester);

    expect(find.text(l10n.certTitle), findsWidgets);
    expect(find.text(l10n.certTagline), findsOneWidget);
    expect(find.text(l10n.certAdd), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await app.close();
  });

  testWidgets('no certificates shows the empty state', (tester) async {
    final app = await openList(tester);

    expect(find.text(r'$ ls certificates/ → 0'), findsOneWidget);
    expect(find.text(l10n.certEmptyTitle), findsOneWidget);
    expect(find.text(l10n.certEmptyBody), findsOneWidget);
    await app.close();
  });

  testWidgets('rows show their values in the order given', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.certificates.items.addAll([
        aCertificate(
          title: 'A very long title ' * 8,
          tags: ['one', 'two', 'three', 'four'],
          file: aFile(kind: CertificateFileKind.pdf, name: 'a.pdf'),
          expiryDate: DateTime(2026, 12, 4),
        ),
        aCertificate(id: 2, title: 'Second', expiryDate: DateTime(2027, 1, 4)),
        aCertificate(id: 3, title: 'Third'),
      ]),
    );

    expect(find.byType(CertificateRow), findsNWidgets(3));
    expect(find.text('Example Academy'), findsNWidgets(3));
    expect(find.text('14 Mar 2025'), findsNWidgets(3));
    expect(find.byType(CertificateFileTile), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.text(l10n.statusExpired), findsOneWidget);
    expect(find.text(l10n.statusExpiring), findsOneWidget);
    expect(find.text(l10n.statusActive), findsOneWidget);
    expect(find.text('two'), findsOneWidget);
    expect(find.text('three'), findsNothing);
    expect(find.text('+2'), findsOneWidget);
    expect(
      tester.widget<Text>(find.textContaining('A very long')).overflow,
      TextOverflow.ellipsis,
    );
    expect(
      tester.getTopLeft(find.text('Second')).dy,
      lessThan(tester.getTopLeft(find.text('Third')).dy),
    );
    await app.close();
  });

  testWidgets('Arabic dates use Arabic months and Western digits', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('ar')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final app = await openList(
      tester,
      arrange: (app) => app.certificates.items.add(aCertificate()),
    );

    expect(find.text('14 مارس 2025'), findsOneWidget);
    await app.close();
  });

  testWidgets('the status follows the date when the app resumes', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.certificates.items.add(
        aCertificate(expiryDate: DateTime(2026, 12, 5)),
      ),
    );
    expect(find.text(l10n.statusExpiring), findsOneWidget);

    await app.background(const Duration(days: 1));

    expect(find.text(l10n.statusExpired), findsOneWidget);
    await app.close();
  });

  testWidgets('the status follows the date on return from a screen', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.certificates.items.add(
        aCertificate(expiryDate: DateTime(2026, 12, 5)),
      ),
    );
    await app.tap(find.byType(CertificateRow));
    app.clock.advance(const Duration(days: 1));

    await app.tap(find.byType(BackButton));

    expect(find.text(l10n.statusExpired), findsOneWidget);
    await app.close();
  });

  testWidgets('placeholders show while reading, without the add button', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    final hold = app.certificates.holdReads = Completer<void>();

    await tester.ensureVisible(find.byType(HomeCertificatesRow));
    await tester.tap(find.byType(HomeCertificatesRow));
    await app.pumpFrames();

    expect(find.byType(CertificatesSkeleton), findsOneWidget);
    expect(find.text(l10n.certAdd), findsNothing);
    hold.complete();
    await tester.pumpAndSettle();
    expect(find.text(l10n.certAdd), findsOneWidget);
    await app.close();
  });

  testWidgets('a read failure is never shown as empty', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    app.certificates.isUnreadable = true;
    await app.tap(find.byType(HomeCertificatesRow));

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text(l10n.certEmptyTitle), findsNothing);
    app.certificates.isUnreadable = false;
    await app.tapText(l10n.retry);

    expect(find.text(l10n.certEmptyTitle), findsOneWidget);
    await app.close();
  });
}
