import 'package:flutter/material.dart';

import '../app_dimensions.dart';
import '../app_palette.dart';
import '../app_typography.dart';

/// Cards, rows, overlays and feedback.
ThemeData withSurfaceThemes(
  ThemeData theme,
  AppPalette palette,
  AppTypography type,
) {
  final popoverShape = RoundedRectangleBorder(
    borderRadius: AppRadius.mediumAll,
    side: BorderSide(color: palette.borderStrong),
  );

  return theme.copyWith(
    cardTheme: CardThemeData(
      color: palette.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mediumAll,
        side: BorderSide(color: palette.border),
      ),
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: AppSizes.listRowMinHeight,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      iconColor: palette.mutedForeground,
      titleTextStyle: type.button,
      subtitleTextStyle: type.bodySmall.copyWith(
        color: palette.mutedForeground,
      ),
      leadingAndTrailingTextStyle: type.caption,
    ),
    dividerTheme: DividerThemeData(
      color: palette.border,
      thickness: AppSizes.borderWidth,
      space: AppSizes.borderWidth,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.popover,
      elevation: 0,
      barrierColor: palette.overlay,
      shape: popoverShape,
      titleTextStyle: type.title.copyWith(fontSize: 18),
      contentTextStyle: type.bodySmall.copyWith(color: palette.mutedForeground),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: palette.popover,
      elevation: 0,
      shape: popoverShape,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.popover,
      modalBackgroundColor: palette.popover,
      modalBarrierColor: palette.overlay,
      elevation: 0,
      modalElevation: 0,
      dragHandleColor: palette.borderStrong,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.medium),
        ),
        side: BorderSide(color: palette.borderStrong),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.popover,
      elevation: 0,
      shape: popoverShape,
      textStyle: type.label,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: palette.popover,
        border: Border.all(color: palette.borderStrong),
        borderRadius: AppRadius.smallAll,
      ),
      textStyle: type.caption.copyWith(color: palette.foreground),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.popover,
      contentTextStyle: type.bodySmall,
      actionTextColor: palette.foreground,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      shape: popoverShape,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.foreground,
      linearTrackColor: palette.border,
      linearMinHeight: AppSizes.progressHeight,
      borderRadius: AppRadius.fullAll,
    ),
  );
}
