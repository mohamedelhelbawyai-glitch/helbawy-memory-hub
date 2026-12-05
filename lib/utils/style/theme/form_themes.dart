import 'package:flutter/material.dart';

import '../../../shared/widgets/app_icon.dart';
import '../../assets/app_assets_icons.dart';
import '../app_dimensions.dart';
import '../app_palette.dart';
import '../app_typography.dart';

/// Inputs and selection controls.
ThemeData withFormThemes(
  ThemeData theme,
  AppPalette palette,
  AppTypography type,
) {
  return theme.copyWith(
    inputDecorationTheme: _inputTheme(palette, type),
    checkboxTheme: CheckboxThemeData(
      fillColor: _whenSelected(palette.foreground, palette.background),
      checkColor: WidgetStatePropertyAll(palette.background),
      side: BorderSide(color: palette.input, width: 1.5),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.smallAll),
    ),
    radioTheme: RadioThemeData(
      fillColor: _whenSelected(palette.foreground, palette.input),
    ),
    switchTheme: SwitchThemeData(
      trackColor: _whenSelected(palette.primary, palette.card),
      trackOutlineColor: _whenSelected(palette.primary, palette.input),
      thumbColor: _whenSelected(
        palette.primaryForeground,
        palette.mutedForeground,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: palette.foreground,
      inactiveTrackColor: palette.border,
      thumbColor: palette.foreground,
      trackHeight: AppSizes.progressHeight,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      selectedIcon: const AppIcon(AppAssetsIcons.check),
      style: ButtonStyle(
        backgroundColor: _whenSelected(palette.background, palette.card),
        foregroundColor: _whenSelected(
          palette.foreground,
          palette.mutedForeground,
        ),
        side: WidgetStatePropertyAll(BorderSide(color: palette.borderStrong)),
        textStyle: WidgetStatePropertyAll(
          type.label.copyWith(color: Colors.transparent),
        ),
        minimumSize: const WidgetStatePropertyAll(
          Size.square(AppSizes.touchTarget),
        ),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.mediumAll),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.background,
      selectedColor: palette.foreground,
      disabledColor: palette.card,
      checkmarkColor: palette.background,
      deleteIconColor: palette.mutedForeground,
      labelStyle: type.label.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.background
              : palette.foreground,
        ),
      ),
      side: BorderSide(color: palette.borderStrong),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.smallAll),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s8,
      ),
      elevation: 0,
      pressElevation: 0,
    ),
  );
}

InputDecorationThemeData _inputTheme(AppPalette palette, AppTypography type) {
  OutlineInputBorder border(
    Color color, [
    double width = AppSizes.borderWidth,
  ]) => OutlineInputBorder(
    borderRadius: AppRadius.mediumAll,
    borderSide: BorderSide(color: color, width: width),
  );

  return InputDecorationThemeData(
    filled: true,
    fillColor: palette.background,
    contentPadding: const EdgeInsets.all(AppSpacing.s12),
    enabledBorder: border(palette.input),
    focusedBorder: border(palette.ring, AppSizes.focusBorderWidth),
    disabledBorder: border(palette.border),
    errorBorder: border(palette.destructive),
    focusedErrorBorder: border(palette.destructive, AppSizes.focusBorderWidth),
    labelStyle: type.body.copyWith(color: palette.mutedForeground),
    floatingLabelStyle: type.label,
    hintStyle: type.body.copyWith(color: palette.mutedForeground),
    helperStyle: type.bodySmall.copyWith(color: palette.mutedForeground),
    errorStyle: type.bodySmall.copyWith(color: palette.destructive),
    errorMaxLines: 3,
    prefixIconColor: palette.mutedForeground,
    suffixIconColor: palette.mutedForeground,
  );
}

WidgetStateProperty<Color> _whenSelected(Color selected, Color unselected) {
  return WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? selected : unselected,
  );
}
