import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/theme_context.dart';

/// The Settings row that opens Backup.
class BackupRow extends StatelessWidget {
  const BackupRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const AppIcon(AppAssetsIcons.shieldCheck),
      title: Text(l10n.settingsBackupRow),
      subtitle: Text(
        l10n.settingsBackupHelp,
        style: context.typography.bodySmall.copyWith(
          color: context.colors.mutedForeground,
        ),
      ),
      trailing: const AppIcon(AppAssetsIcons.chevronRight),
      onTap: () => context.push(AppRoutes.backup),
    );
  }
}
