import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic color tokens of the design system, one set per brightness.
///
/// The system is monochrome: color only means success, warning or destructive.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.foreground,
    required this.card,
    required this.cardHover,
    required this.popover,
    required this.mutedForeground,
    required this.border,
    required this.borderStrong,
    required this.input,
    required this.primary,
    required this.primaryForeground,
    required this.primaryHover,
    required this.primaryActive,
    required this.success,
    required this.warning,
    required this.destructive,
    required this.destructiveForeground,
    required this.destructiveHover,
  });

  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    background: AppColors.gray0,
    foreground: AppColors.gray900,
    card: AppColors.gray50,
    cardHover: AppColors.gray100,
    popover: AppColors.gray0,
    mutedForeground: AppColors.gray700,
    border: AppColors.gray200,
    borderStrong: AppColors.gray300,
    input: AppColors.gray500,
    primary: AppColors.gray900,
    primaryForeground: AppColors.gray0,
    primaryHover: Color(0xFF2B2B2B),
    primaryActive: Color(0xFF3D3D3D),
    success: AppColors.greenLight,
    warning: AppColors.amberLight,
    destructive: AppColors.redLight,
    destructiveForeground: AppColors.gray0,
    destructiveHover: Color(0xFF9C2424),
  );

  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    background: AppColors.gray1000,
    foreground: AppColors.gray150,
    card: AppColors.gray950,
    cardHover: AppColors.gray900,
    popover: AppColors.gray950,
    mutedForeground: AppColors.gray400,
    border: AppColors.gray850,
    borderStrong: AppColors.gray800,
    input: AppColors.gray600,
    primary: AppColors.gray0,
    primaryForeground: AppColors.gray1000,
    primaryHover: Color(0xFFD9D9D9),
    primaryActive: Color(0xFFBFBFBF),
    success: AppColors.greenDark,
    warning: AppColors.amberDark,
    destructive: AppColors.redDark,
    destructiveForeground: AppColors.gray1000,
    destructiveHover: Color(0xFFEB8585),
  );

  final Brightness brightness;
  final Color background;
  final Color foreground;

  /// Surface one step off [background].
  final Color card;

  /// Surface one step past [card], for hovered and highlighted items.
  final Color cardHover;
  final Color popover;
  final Color mutedForeground;
  final Color border;
  final Color borderStrong;

  /// Border of form controls; keeps a 3:1 contrast, unlike [border].
  final Color input;
  final Color primary;
  final Color primaryForeground;
  final Color primaryHover;
  final Color primaryActive;
  final Color success;
  final Color warning;
  final Color destructive;
  final Color destructiveForeground;
  final Color destructiveHover;

  Color get ring => foreground;
  Color get overlay => background.withValues(alpha: 0.8);
  Color get selection => foreground.withValues(alpha: 0.2);
  Color get successBorder => success.withValues(alpha: 0.45);
  Color get warningBorder => warning.withValues(alpha: 0.45);
  Color get destructiveBorder => destructive.withValues(alpha: 0.45);

  /// Palettes are fixed design tokens, so there is nothing to override.
  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color from, Color to) => Color.lerp(from, to, t)!;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: mix(background, other.background),
      foreground: mix(foreground, other.foreground),
      card: mix(card, other.card),
      cardHover: mix(cardHover, other.cardHover),
      popover: mix(popover, other.popover),
      mutedForeground: mix(mutedForeground, other.mutedForeground),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      input: mix(input, other.input),
      primary: mix(primary, other.primary),
      primaryForeground: mix(primaryForeground, other.primaryForeground),
      primaryHover: mix(primaryHover, other.primaryHover),
      primaryActive: mix(primaryActive, other.primaryActive),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      destructive: mix(destructive, other.destructive),
      destructiveForeground: mix(
        destructiveForeground,
        other.destructiveForeground,
      ),
      destructiveHover: mix(destructiveHover, other.destructiveHover),
    );
  }
}
