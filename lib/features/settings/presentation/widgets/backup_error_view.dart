import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';

/// A backup step failed. [failure] is the name of the failure kind; the text
/// says what happened and, for a restore, that nothing changed.
class BackupErrorView extends StatelessWidget {
  const BackupErrorView({
    super.key,
    required this.failure,
    required this.fallback,
    required this.onRetry,
    required this.onClose,
  });

  /// Said when no more specific text fits.
  final String fallback;
  final String failure;
  final VoidCallback onRetry;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.triangleAlert,
      title: switch (failure) {
        'storageFull' => l10n.storageFullTitle,
        _ => fallback,
      },
      description: switch (failure) {
        'storageFull' => l10n.storageFullBody,
        'backupNotABackup' => l10n.restoreNotBackup,
        'backupFromNewerVersion' => l10n.restoreNewerVersion,
        _ => null,
      },
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          OutlinedButton(onPressed: onClose, child: Text(l10n.restoreClose)),
        ],
      ),
    );
  }
}
