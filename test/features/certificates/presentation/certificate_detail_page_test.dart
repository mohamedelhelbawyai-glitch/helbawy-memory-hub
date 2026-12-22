import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_detail.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/features/certificates/domain/usecases/get_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/open_verification_link.dart';
import 'package:my_hub/features/certificates/domain/usecases/set_certificate_favorite.dart';
import 'package:my_hub/features/certificates/domain/usecases/share_certificate_file.dart';
import 'package:my_hub/features/certificates/domain/usecases/watch_certificates.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_detail_cubit.dart';
import 'package:my_hub/features/certificates/presentation/pages/certificate_detail_page.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_file_preview.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificates_skeleton.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/item_gone.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../../support/certificate_fakes.dart';
import '../../../support/certificate_page_harness.dart';
import '../../../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late FakeCertificates certificates;
  late FakeSharing sharing;
  late FakeLinks links;
  late FakePdfViews pdfViews;

  setUp(() {
    certificates = FakeCertificates();
    sharing = FakeSharing();
    links = FakeLinks();
    pdfViews = FakePdfViews();
  });

  Widget page([int id = 1]) => BlocProvider(
    create: (_) => CertificateDetailCubit(
      id,
      getCertificate: GetCertificate(certificates),
      watchCertificates: WatchCertificates(certificates),
      shareFile: ShareCertificateFile(sharing),
      openLink: OpenVerificationLink(links),
      setFavorite: SetCertificateFavorite(certificates),
    )..load(),
    child: CertificateDetailPage(clock: TestClock().call, pdfViews: pdfViews),
  );

  final pdf = aFile(name: 'cloud.pdf', kind: CertificateFileKind.pdf);

  testWidgets('shows every filled value', (tester) async {
    certificates.items.add(
      aCertificate(
        expiryDate: DateTime(2026, 12, 8),
        credentialId: 'ABC-123',
        link: 'https://example.com/verify',
        description: 'Covers the basics',
        tags: ['aws', 'cloud', 'ops'],
        file: pdf,
      ),
    );

    await pumpPage(tester, page());

    for (final text in [
      l10n.certTitle,
      'Cloud practitioner',
      l10n.statusExpiring,
      'aws',
      'cloud',
      'ops',
      '// ${l10n.fieldIssuer}',
      'Example Academy',
      '14 Mar 2025',
      '8 Dec 2026',
      'Expires in 3 days',
      'ABC-123',
      'preview /nowhere/cloud.pdf',
      'cloud.pdf',
      'PDF · 1.2 MB',
      l10n.fileShare,
      'example.com/verify',
      'Covers the basics',
    ]) {
      expect(find.text(text), findsWidgets, reason: text);
    }
    expect(
      tester.widget<Text>(find.text('example.com/verify')).textDirection,
      TextDirection.ltr,
    );
  });

  testWidgets('the star in the app bar stars and unstars the certificate', (
    tester,
  ) async {
    certificates.items.add(aCertificate());
    await pumpPage(tester, page());

    await tester.tap(find.byTooltip(l10n.certFavoriteAdd));
    await tester.pumpAndSettle();

    expect(certificates.favoriteCalls, [(1, true)]);
    expect(find.byTooltip(l10n.certFavoriteRemove), findsOneWidget);
    expect(find.byTooltip(l10n.certFavoriteAdd), findsNothing);

    await tester.tap(find.byTooltip(l10n.certFavoriteRemove));
    await tester.pumpAndSettle();

    expect(certificates.favoriteCalls.last, (1, false));
    expect(find.byTooltip(l10n.certFavoriteAdd), findsOneWidget);
  });

  testWidgets('a failed star is put back with a message', (tester) async {
    certificates.items.add(aCertificate());
    certificates.favoriteFailure = FailureKind.saveFailed;
    await pumpPage(tester, page());

    await tester.tap(find.byTooltip(l10n.certFavoriteAdd));
    await tester.pumpAndSettle();

    expect(find.byTooltip(l10n.certFavoriteAdd), findsOneWidget);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
  });

  testWidgets('leaves out what was not filled', (tester) async {
    certificates.items.add(aCertificate());

    await pumpPage(tester, page());

    expect(find.text(l10n.expiryNone), findsOneWidget);
    expect(find.text(l10n.fileNone), findsOneWidget);
    expect(find.text(l10n.fileShare), findsNothing);
    expect(find.text('// ${l10n.fieldCredentialId}'), findsNothing);
    expect(find.text('// ${l10n.fieldLink}'), findsNothing);
    expect(find.text('// ${l10n.fieldDescription}'), findsNothing);
  });

  for (final language in ['en', 'ar']) {
    for (final (days, key) in [(0, 'today'), (1, 'in'), (-2, 'ago')]) {
      testWidgets('the expiry line for $days days ($language)', (tester) async {
        final strings = lookupAppLocalizations(Locale(language));
        certificates.items.add(
          aCertificate(expiryDate: DateTime(2026, 12, 5 + days)),
        );

        await pumpPage(tester, page(), locale: Locale(language));

        expect(
          find.text(switch (key) {
            'today' => strings.expiryToday,
            'in' => strings.expiresInDays(days),
            _ => strings.expiredDaysAgo(-days),
          }),
          findsOneWidget,
        );
      });
    }
  }

  testWidgets('an unavailable file is said so and not shared', (tester) async {
    certificates.items.add(aCertificate(file: pdf));
    certificates.conditions[1] = const UnavailableFile();

    await pumpPage(tester, page());

    expect(find.text(l10n.fileUnreadable), findsOneWidget);
    expect(find.text('Cloud practitioner'), findsOneWidget);
    expect(find.text(l10n.fileShare), findsNothing);
    expect(find.byType(CertificateFilePreview), findsNothing);
  });

  testWidgets('a preview that fails to render removes Share', (tester) async {
    certificates.items.add(aCertificate(file: pdf));
    await pumpPage(tester, page());

    pdfViews.previewUnreadable!();
    await tester.pumpAndSettle();

    expect(find.text(l10n.fileUnreadable), findsOneWidget);
    expect(find.text(l10n.fileShare), findsNothing);
  });

  for (final isShare in [true, false]) {
    testWidgets('a failed ${isShare ? 'share' : 'link'} is told here', (
      tester,
    ) async {
      certificates.items.add(
        aCertificate(file: pdf, link: 'http://example.com'),
      );
      sharing.fails = true;
      links.fails = true;
      await pumpPage(tester, page());

      final target = find.text(isShare ? l10n.fileShare : 'example.com');
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();

      expect(
        find.text(isShare ? l10n.shareFailed : l10n.linkFailed),
        findsOneWidget,
      );
      expect(find.text('Cloud practitioner'), findsOneWidget);
    });
  }

  testWidgets('shows a placeholder while reading', (tester) async {
    final hold = certificates.holdReads = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page(),
      ),
    );
    await tester.pump();

    expect(find.byType(CertificatesSkeleton), findsOneWidget);
    hold.complete();
  });

  testWidgets('a read failure offers retry and reset', (tester) async {
    certificates.isUnreadable = true;

    await pumpPage(tester, page());

    expect(find.byType(StoredDataError), findsOneWidget);
  });

  testWidgets('a missing certificate leads back to the list', (tester) async {
    await pumpPage(tester, page(-1));

    expect(find.byType(ItemGone), findsOneWidget);
    expect(find.text(l10n.goneTitle), findsOneWidget);
    expect(find.text(l10n.goneBody), findsOneWidget);
    expect(find.text(l10n.backToList), findsOneWidget);
  });

  testWidgets('an image keeps its colors in the dark theme', (tester) async {
    certificates.items.add(aCertificate(file: aFile()));

    await pumpPage(tester, page(), theme: AppTheme.dark);

    final preview = find.byType(CertificateFilePreview);
    final image = tester.widget<Image>(
      find.descendant(of: preview, matching: find.byType(Image)),
    );
    expect(image.color, isNull);
    expect(image.colorBlendMode, isNull);
    expect(
      find.ancestor(of: preview, matching: find.byType(ColorFiltered)),
      findsNothing,
    );
  });
}
