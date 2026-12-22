import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/theme_context.dart';

/// The Settings row that opens Recently Deleted.
class RecentlyDeletedRow extends StatelessWidget {
  const RecentlyDeletedRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const AppIcon(AppAssetsIcons.trash2),
      title: Text(l10n.recentlyDeletedTitle),
      subtitle: Text(
        l10n.recentlyDeletedRowHelp,
        style: context.typography.bodySmall.copyWith(
          color: context.colors.mutedForeground,
        ),
      ),
      trailing: const AppIcon(AppAssetsIcons.chevronRight),
      onTap: () => context.push(AppRoutes.recentlyDeleted),
    );
  }
}
