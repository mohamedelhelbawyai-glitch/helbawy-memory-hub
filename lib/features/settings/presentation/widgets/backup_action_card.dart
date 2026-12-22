import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// One thing the owner can do on the Backup page.
class BackupActionCard extends StatelessWidget {
  const BackupActionCard({
    super.key,
    required this.iconPath,
    required this.title,
    required this.help,
    required this.onTap,
  });

  final String iconPath;
  final String title;
  final String help;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          AppIcon(iconPath),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(title, style: context.typography.title),
                Text(
                  help,
                  style: context.typography.bodySmall.copyWith(
                    color: context.colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const AppIcon(AppAssetsIcons.chevronRight),
        ],
      ),
    );
  }
}
