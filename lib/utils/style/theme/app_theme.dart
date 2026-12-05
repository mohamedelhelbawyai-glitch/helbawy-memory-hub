import 'package:flutter/material.dart';

import '../app_dimensions.dart';
import '../app_palette.dart';
import '../app_typography.dart';
import 'button_themes.dart';
import 'form_themes.dart';
import 'navigation_themes.dart';
import 'surface_themes.dart';

/// Builds the Material themes from the design tokens.
abstract final class AppTheme {
  static final ThemeData light = _build(AppPalette.light, isArabic: false);
  static final ThemeData dark = _build(AppPalette.dark, isArabic: false);
  static final ThemeData _lightArabic = _build(
    AppPalette.light,
    isArabic: true,
  );
  static final ThemeData _darkArabic = _build(AppPalette.dark, isArabic: true);

  /// Swaps in the Arabic type when the app language is Arabic.
  ///
  /// Pass it to `MaterialApp.builder`, where the resolved locale and
  /// brightness are known.
  static Widget localized(BuildContext context, Widget? child) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = switch ((isDark, isArabic)) {
      (false, false) => light,
      (false, true) => _lightArabic,
      (true, false) => dark,
      (true, true) => _darkArabic,
    };
    return Theme(data: theme, child: child ?? const SizedBox.shrink());
  }

  static ThemeData _build(AppPalette palette, {required bool isArabic}) {
    final type = AppTypography.of(palette, isArabic: isArabic);
    final base = ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: _colorScheme(palette),
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      textTheme: type.textTheme,
      primaryTextTheme: type.textTheme,
      iconTheme: IconThemeData(color: palette.foreground, size: AppSizes.icon),
      // Depth comes from borders and surface steps, never shadows or ripples.
      shadowColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      highlightColor: palette.cardHover,
      hoverColor: palette.cardHover,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.foreground,
        selectionColor: palette.selection,
        selectionHandleColor: palette.foreground,
      ),
      extensions: [palette, type],
    );
    return withSurfaceThemes(
      withNavigationThemes(
        withFormThemes(withButtonThemes(base, palette, type), palette, type),
        palette,
        type,
      ),
      palette,
      type,
    );
  }

  static ColorScheme _colorScheme(AppPalette palette) {
    return ColorScheme(
      brightness: palette.brightness,
      primary: palette.primary,
      onPrimary: palette.primaryForeground,
      primaryContainer: palette.cardHover,
      onPrimaryContainer: palette.foreground,
      secondary: palette.foreground,
      onSecondary: palette.background,
      secondaryContainer: palette.cardHover,
      onSecondaryContainer: palette.foreground,
      tertiary: palette.foreground,
      onTertiary: palette.background,
      error: palette.destructive,
      onError: palette.destructiveForeground,
      errorContainer: palette.card,
      onErrorContainer: palette.destructive,
      surface: palette.background,
      onSurface: palette.foreground,
      onSurfaceVariant: palette.mutedForeground,
      surfaceContainerLowest: palette.background,
      surfaceContainerLow: palette.card,
      surfaceContainer: palette.card,
      surfaceContainerHigh: palette.popover,
      surfaceContainerHighest: palette.cardHover,
      outline: palette.input,
      outlineVariant: palette.border,
      inverseSurface: palette.foreground,
      onInverseSurface: palette.background,
      inversePrimary: palette.background,
      shadow: Colors.transparent,
      surfaceTint: Colors.transparent,
    );
  }
}
