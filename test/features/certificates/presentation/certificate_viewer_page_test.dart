import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_detail.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/features/certificates/domain/usecases/get_certificate.dart';
import 'package:my_hub/features/certificates/domain/usecases/watch_certificates.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_viewer_cubit.dart';
import 'package:my_hub/features/certificates/presentation/pages/certificate_viewer_page.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_gone.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/shimmer_container.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../../support/certificate_fakes.dart';
import '../../../support/certificate_page_harness.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  late FakeCertificates certificates;
  late FakePdfViews pdfViews;

  setUp(() {
    certificates = FakeCertificates();
    pdfViews = FakePdfViews();
  });

  Widget page() => BlocProvider(
    create: (_) => CertificateViewerCubit(
      1,
      getCertificate: GetCertificate(certificates),
      watchCertificates: WatchCertificates(certificates),
    )..load(),
    child: CertificateViewerPage(pdfViews: pdfViews),
  );

  void addPdf() => certificates.items.add(
    aCertificate(
      file: aFile(name: 'a.pdf', kind: CertificateFileKind.pdf),
    ),
  );

  testWidgets('an image can be zoomed, in its own colors', (tester) async {
    certificates.items.add(aCertificate(file: aFile()));

    await pumpPage(tester, page(), theme: AppTheme.dark);

    expect(find.text('proof.jpg'), findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(
        of: find.byType(InteractiveViewer),
        matching: find.byType(Image),
      ),
    );
    expect(image.color, isNull);
  });

  testWidgets('a PDF shows which page is in view', (tester) async {
    addPdf();
    await pumpPage(tester, page(), theme: AppTheme.dark);
    expect(find.text('pages /nowhere/a.pdf'), findsOneWidget);

    pdfViews.showPage!(2, 5);
    await tester.pumpAndSettle();

    expect(find.text('Page 2 of 5'), findsOneWidget);
  });

  testWidgets('a PDF that cannot be drawn is said so', (tester) async {
    addPdf();
    await pumpPage(tester, page());

    pdfViews.pagesUnreadable!();
    await tester.pumpAndSettle();

    expect(find.text(l10n.fileUnreadable), findsOneWidget);
    expect(find.text('a.pdf'), findsOneWidget);
  });

  testWidgets('an unavailable file is said so', (tester) async {
    addPdf();
    certificates.conditions[1] = const UnavailableFile();

    await pumpPage(tester, page());

    expect(find.text(l10n.fileUnreadable), findsOneWidget);
  });

  testWidgets('a missing certificate is gone', (tester) async {
    await pumpPage(tester, page());

    expect(find.byType(CertificateGone), findsOneWidget);
  });

  testWidgets('shows a placeholder while reading', (tester) async {
    addPdf();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page(),
      ),
    );

    expect(find.byType(ShimmerContainer), findsOneWidget);
  });

  for (final way in ['Close', 'system back']) {
    testWidgets('$way leaves the viewer', (tester) async {
      addPdf();
      await pumpPage(tester, page());

      if (way == 'Close') {
        await tester.tap(find.byTooltip(l10n.viewerClose));
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();

      expect(find.text('below'), findsOneWidget);
    });
  }
}
