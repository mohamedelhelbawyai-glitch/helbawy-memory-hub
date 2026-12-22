import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

/// Pumps [child] inside the app's theme and localizations.
Future<void> pumpLocalized(
  WidgetTester tester,
  Widget child, {
  String language = 'en',
  bool isDark = false,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      theme: isDark ? AppTheme.dark : AppTheme.light,
      builder: AppTheme.localized,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}
