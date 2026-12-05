import 'package:flutter/material.dart';

import '../../utils/style/app_dimensions.dart';
import '../../utils/style/app_palette.dart';
import '../../utils/style/theme_context.dart';

enum AppBadgeVariant {
  neutral,
  outline,
  inverted,
  success,
  warning,
  destructive,
}

/// A small status or category label. Status colors are never used as a fill.
class AppBadge extends StatelessWidget {
  const AppBadge(
    this.label, {
    super.key,
    this.variant = AppBadgeVariant.neutral,
  });

  final String label;
  final AppBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final (:fill, :border, :text) = _colorsOf(context.colors);

    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.badgeHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: fill,
        border: Border.all(color: border),
        borderRadius: AppRadius.smallAll,
      ),
      child: Text(
        label,
        style: context.typography.caption.copyWith(
          color: text,
          height: 1.1,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  ({Color fill, Color border, Color text}) _colorsOf(AppPalette palette) {
    const clear = Colors.transparent;
    return switch (variant) {
      AppBadgeVariant.neutral => (
        fill: palette.card,
        border: palette.borderStrong,
        text: palette.foreground,
      ),
      AppBadgeVariant.outline => (
        fill: clear,
        border: palette.borderStrong,
        text: palette.mutedForeground,
      ),
      AppBadgeVariant.inverted => (
        fill: palette.foreground,
        border: palette.foreground,
        text: palette.background,
      ),
      AppBadgeVariant.success => (
        fill: clear,
        border: palette.successBorder,
        text: palette.success,
      ),
      AppBadgeVariant.warning => (
        fill: clear,
        border: palette.warningBorder,
        text: palette.warning,
      ),
      AppBadgeVariant.destructive => (
        fill: clear,
        border: palette.destructiveBorder,
        text: palette.destructive,
      ),
    };
  }
}
