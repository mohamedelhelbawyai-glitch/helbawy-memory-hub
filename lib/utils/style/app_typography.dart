import 'package:flutter/material.dart';

import 'app_fonts.dart';
import 'app_palette.dart';

/// The type scale of the design system, at its mobile sizes.
///
/// Read it with `context.typography`. Arabic text uses IBM Plex Sans Arabic
/// without letter spacing, because tracking breaks the joined letters.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.display,
    required this.h1,
    required this.h2,
    required this.h3,
    required this.h4,
    required this.title,
    required this.bodyLarge,
    required this.body,
    required this.bodySmall,
    required this.reading,
    required this.button,
    required this.label,
    required this.caption,
    required this.code,
  });

  factory AppTypography.of(AppPalette palette, {required bool isArabic}) {
    final structure = _TypeFace(
      family: isArabic ? AppFonts.arabic : AppFonts.mono,
      fallback: isArabic ? AppFonts.mono : AppFonts.arabic,
      color: palette.foreground,
      keepsTracking: !isArabic,
    );
    final text = _TypeFace(
      family: isArabic ? AppFonts.arabic : AppFonts.sans,
      fallback: isArabic ? AppFonts.sans : AppFonts.arabic,
      color: palette.foreground,
      keepsTracking: !isArabic,
    );
    // Code and commands stay in the mono face in every language.
    final terminal = _TypeFace(
      family: AppFonts.mono,
      fallback: AppFonts.arabic,
      color: palette.foreground,
      keepsTracking: true,
    );
    const regular = FontWeight.w400;
    const medium = FontWeight.w500;
    const semiBold = FontWeight.w600;

    return AppTypography(
      display: structure.style(40, 1.05, semiBold, tracking: -0.04),
      h1: structure.style(32, 1.1, semiBold, tracking: -0.03),
      h2: structure.style(26, 1.15, semiBold, tracking: -0.025),
      h3: structure.style(21, 1.25, semiBold, tracking: -0.015),
      h4: structure.style(20, 1.3, medium, tracking: -0.01),
      title: structure.style(16, 1.4, semiBold, tracking: -0.01),
      bodyLarge: text.style(18, 1.6, regular),
      body: text.style(16, 1.6, regular),
      bodySmall: text.style(14, 1.5, regular),
      reading: text.style(17, 1.7, regular),
      button: structure.style(14, 1.2, medium),
      label: structure.style(13, 1.4, medium),
      caption: structure
          .style(12, 1.4, regular)
          .copyWith(color: palette.mutedForeground),
      code: terminal.style(14, 1.6, regular),
    );
  }

  final TextStyle display;
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle h3;
  final TextStyle h4;

  /// App bar, card and empty state titles.
  final TextStyle title;
  final TextStyle bodyLarge;
  final TextStyle body;
  final TextStyle bodySmall;

  /// Long-form text such as notes.
  final TextStyle reading;
  final TextStyle button;
  final TextStyle label;

  /// The smallest allowed size; muted by default.
  final TextStyle caption;
  final TextStyle code;

  /// The scale mapped to the Material roles that Flutter widgets read.
  TextTheme get textTheme => TextTheme(
    displayLarge: display,
    displayMedium: h1,
    displaySmall: h2,
    headlineLarge: h1,
    headlineMedium: h2,
    headlineSmall: h3,
    titleLarge: h4,
    titleMedium: title,
    titleSmall: button,
    bodyLarge: body,
    bodyMedium: bodySmall,
    bodySmall: caption,
    labelLarge: button,
    labelMedium: label,
    labelSmall: caption,
  );

  /// Type styles are rebuilt from the palette, so there is nothing to override.
  @override
  AppTypography copyWith() => this;

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    TextStyle mix(TextStyle from, TextStyle to) => TextStyle.lerp(from, to, t)!;
    return AppTypography(
      display: mix(display, other.display),
      h1: mix(h1, other.h1),
      h2: mix(h2, other.h2),
      h3: mix(h3, other.h3),
      h4: mix(h4, other.h4),
      title: mix(title, other.title),
      bodyLarge: mix(bodyLarge, other.bodyLarge),
      body: mix(body, other.body),
      bodySmall: mix(bodySmall, other.bodySmall),
      reading: mix(reading, other.reading),
      button: mix(button, other.button),
      label: mix(label, other.label),
      caption: mix(caption, other.caption),
      code: mix(code, other.code),
    );
  }
}

class _TypeFace {
  const _TypeFace({
    required this.family,
    required this.fallback,
    required this.color,
    required this.keepsTracking,
  });

  final String family;
  final String fallback;
  final Color color;
  final bool keepsTracking;

  /// [tracking] is in em, as in the design tokens.
  TextStyle style(
    double size,
    double height,
    FontWeight weight, {
    double tracking = 0,
  }) {
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: [fallback],
      fontSize: size,
      height: height,
      fontWeight: weight,
      letterSpacing: keepsTracking ? tracking * size : 0,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }
}
