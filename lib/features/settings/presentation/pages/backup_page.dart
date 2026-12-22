import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../widgets/backup_action_card.dart';

/// Settings > Backup: export everything to one file, or restore from one.
class BackupPage extends StatelessWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: AppBar(title: Text(l10n.backupTitle)),
      sectionSpacing: AppSpacing.s16,
      children: [
        CommandHeader(
          command: 'tar -czf backup',
          title: l10n.backupTitle,
          subtitle: l10n.backupIntro,
        ),
        BackupActionCard(
          iconPath: AppAssetsIcons.download,
          title: l10n.backupExport,
          help: l10n.backupExportHelp,
          onTap: () => context.push(AppRoutes.exportBackup),
        ),
        BackupActionCard(
          iconPath: AppAssetsIcons.upload,
          title: l10n.backupRestore,
          help: l10n.backupRestoreHelp,
          onTap: () => context.push(AppRoutes.restoreBackup),
        ),
      ],
    );
  }
}
