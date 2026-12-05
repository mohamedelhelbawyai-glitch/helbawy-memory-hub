import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/utils/style/app_fonts.dart';
import 'package:my_hub/utils/style/app_palette.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';
import 'package:my_hub/utils/style/theme_context.dart';

void main() {
  Future<BuildContext> pumpThemed(
    WidgetTester tester, {
    required String language,
    required ThemeMode mode,
  }) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        builder: AppTheme.localized,
        home: Builder(
          builder: (innerContext) {
            context = innerContext;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return context;
  }

  for (final (mode, palette) in [
    (ThemeMode.light, AppPalette.light),
    (ThemeMode.dark, AppPalette.dark),
  ]) {
    testWidgets('uses the ${mode.name} palette', (tester) async {
      final context = await pumpThemed(tester, language: 'en', mode: mode);

      expect(context.colors, palette);
      expect(Theme.of(context).scaffoldBackgroundColor, palette.background);
    });
  }

  testWidgets('sets English headings in the mono face', (tester) async {
    final context = await pumpThemed(
      tester,
      language: 'en',
      mode: ThemeMode.light,
    );

    expect(context.typography.h1.fontFamily, AppFonts.mono);
    expect(context.typography.body.fontFamily, AppFonts.sans);
    expect(context.typography.h1.letterSpacing, isNegative);
  });

  testWidgets('sets Arabic text without tracking', (tester) async {
    final context = await pumpThemed(
      tester,
      language: 'ar',
      mode: ThemeMode.dark,
    );

    expect(context.typography.h1.fontFamily, AppFonts.arabic);
    expect(context.typography.h1.letterSpacing, 0);
    expect(context.typography.code.fontFamily, AppFonts.mono);
    expect(context.colors, AppPalette.dark);
  });
}
