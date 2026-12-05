import 'package:flutter/material.dart';

import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

class TagPill extends StatelessWidget {
  const TagPill(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.badgeHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
        borderRadius: AppRadius.smallAll,
      ),
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: context.typography.caption,
      ),
    );
  }
}
