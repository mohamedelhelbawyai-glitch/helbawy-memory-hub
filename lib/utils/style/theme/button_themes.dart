import 'package:flutter/material.dart';

import '../app_dimensions.dart';
import '../app_motion.dart';
import '../app_palette.dart';
import '../app_typography.dart';

/// The four button looks: `FilledButton` is primary, `OutlinedButton` is
/// secondary, `TextButton` is ghost, and [destructive] is for deletions.
abstract final class AppButtonStyles {
  static ButtonStyle primary(AppPalette palette, AppTypography type) => _style(
    type,
    palette,
    fill: palette.primary,
    hoverFill: palette.primaryHover,
    pressedFill: palette.primaryActive,
    foreground: palette.primaryForeground,
  );

  static ButtonStyle secondary(AppPalette palette, AppTypography type) =>
      _style(
        type,
        palette,
        fill: palette.background,
        hoverFill: palette.cardHover,
        pressedFill: palette.border,
        foreground: palette.foreground,
        border: palette.borderStrong,
      );

  static ButtonStyle ghost(AppPalette palette, AppTypography type) => _style(
    type,
    palette,
    fill: Colors.transparent,
    hoverFill: palette.cardHover,
    pressedFill: palette.border,
    foreground: palette.foreground,
    disabledFill: Colors.transparent,
    disabledBorder: Colors.transparent,
  );

  static ButtonStyle destructive(AppPalette palette, AppTypography type) =>
      _style(
        type,
        palette,
        fill: palette.destructive,
        hoverFill: palette.destructiveHover,
        pressedFill: palette.destructiveHover,
        foreground: palette.destructiveForeground,
      );

  static ButtonStyle _style(
    AppTypography type,
    AppPalette palette, {
    required Color fill,
    required Color hoverFill,
    required Color pressedFill,
    required Color foreground,
    Color border = Colors.transparent,
    Color? disabledFill,
    Color? disabledBorder,
  }) {
    Color resolveForeground(Set<WidgetState> states) =>
        states.contains(WidgetState.disabled)
        ? palette.mutedForeground
        : foreground;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return disabledFill ?? palette.card;
        }
        if (states.contains(WidgetState.pressed)) return pressedFill;
        if (states.contains(WidgetState.hovered)) return hoverFill;
        return fill;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(resolveForeground),
      iconColor: WidgetStateProperty.resolveWith(resolveForeground),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: disabledBorder ?? palette.border);
        }
        if (states.contains(WidgetState.focused)) {
          return BorderSide(
            color: palette.ring,
            width: AppSizes.focusBorderWidth,
          );
        }
        return BorderSide(color: border);
      }),
      // The text color comes from foregroundColor, so the style carries none.
      textStyle: WidgetStatePropertyAll(
        type.button.copyWith(color: Colors.transparent),
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(0),
      iconSize: const WidgetStatePropertyAll(AppSizes.iconSmall),
      minimumSize: const WidgetStatePropertyAll(
        Size(AppSizes.touchTarget, AppSizes.touchTarget),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.mediumAll),
      ),
      animationDuration: AppMotion.fast,
      splashFactory: NoSplash.splashFactory,
    );
  }
}

ThemeData withButtonThemes(
  ThemeData theme,
  AppPalette palette,
  AppTypography type,
) {
  final primary = AppButtonStyles.primary(palette, type);
  return theme.copyWith(
    filledButtonTheme: FilledButtonThemeData(style: primary),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primary),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: AppButtonStyles.secondary(palette, type),
    ),
    textButtonTheme: TextButtonThemeData(
      style: AppButtonStyles.ghost(palette, type),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: palette.foreground,
        disabledForegroundColor: palette.mutedForeground,
        hoverColor: palette.cardHover,
        highlightColor: palette.cardHover,
        iconSize: AppSizes.icon,
        minimumSize: const Size.square(AppSizes.touchTarget),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mediumAll),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: palette.primary,
      foregroundColor: palette.primaryForeground,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mediumAll),
    ),
  );
}
