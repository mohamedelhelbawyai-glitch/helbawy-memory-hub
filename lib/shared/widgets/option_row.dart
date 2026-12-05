import 'package:flutter/material.dart';

import '../../utils/assets/app_assets_icons.dart';
import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';
import 'app_icon.dart';

/// One choice in a single-choice list. The selected row shows a check.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.iconPath,
    this.description,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String? iconPath;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final iconPath = this.iconPath;
    final description = this.description;

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? palette.card : palette.background,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mediumAll,
          side: BorderSide(
            color: isSelected ? palette.foreground : palette.borderStrong,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mediumAll,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.listRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  if (iconPath != null) AppIcon(iconPath),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: context.typography.button),
                        if (description != null)
                          Text(
                            description,
                            style: context.typography.caption.copyWith(
                              color: palette.mutedForeground,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isSelected) const AppIcon(AppAssetsIcons.check),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
