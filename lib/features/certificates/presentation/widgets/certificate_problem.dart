import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// A line that says what is wrong, announced to screen readers.
class CertificateProblem extends StatelessWidget {
  const CertificateProblem(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.destructive;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          AppIcon(
            AppAssetsIcons.circleAlert,
            size: AppSizes.iconSmall,
            color: color,
          ),
          Expanded(
            child: Text(
              message,
              style: context.typography.bodySmall.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
