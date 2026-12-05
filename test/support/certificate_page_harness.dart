import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_pdf_views.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

/// Records what the screen asked of PDF drawing, which needs a device.
class FakePdfViews extends CertificatePdfViews {
  VoidCallback? previewUnreadable;
  VoidCallback? pagesUnreadable;
  void Function(int page, int total)? showPage;

  @override
  Widget preview({required String path, required VoidCallback onUnreadable}) {
    previewUnreadable = onUnreadable;
    return Text('preview $path');
  }

  @override
  Widget pages({
    required String path,
    required void Function(int page, int total) onPageShown,
    required VoidCallback onUnreadable,
  }) {
    showPage = onPageShown;
    pagesUnreadable = onUnreadable;
    return Text('pages $path');
  }
}

/// Shows one certificate screen above a blank one, so it can be closed.
Future<void> pumpPage(
  WidgetTester tester,
  Widget page, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  final router = GoRouter(
    initialLocation: '/page',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Text('below'),
        routes: [GoRoute(path: 'page', builder: (_, _) => page)],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      theme: theme ?? AppTheme.light,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
}
