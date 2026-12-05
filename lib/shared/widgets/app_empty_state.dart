import 'package:flutter/material.dart';

import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';
import 'app_icon.dart';
import 'dashed_border.dart';

/// Shown in place of content that does not exist yet. The dashed border is
/// reserved for empty states.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.iconPath,
    required this.title,
    this.description,
    this.action,
    this.command,
  });

  final String iconPath;
  final String title;
  final String? description;
  final Widget? action;

  /// A shell command shown above the title; it is not translated.
  final String? command;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final description = this.description;

    return DashedBorder(
      color: palette.borderStrong,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s24,
          vertical: AppSpacing.s32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: AppSizes.emptyStateIconBox,
              height: AppSizes.emptyStateIconBox,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: palette.borderStrong),
                borderRadius: AppRadius.mediumAll,
              ),
              child: AppIcon(iconPath, color: palette.mutedForeground),
            ),
            if (command case final command?)
              Text(
                command,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: context.typography.caption,
              ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.typography.title,
            ),
            if (description != null)
              Text(
                description,
                textAlign: TextAlign.center,
                style: context.typography.bodySmall.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
            ?action,
          ],
        ),
      ),
    );
  }
}
