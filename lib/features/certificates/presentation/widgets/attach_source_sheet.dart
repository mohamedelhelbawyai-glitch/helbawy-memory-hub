import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/attach_outcome.dart';

/// Asks where the file comes from. Completes with null on Cancel.
Future<AttachSource?> showAttachSourceSheet(BuildContext context) =>
    showModalBottomSheet<AttachSource>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _AttachSourceSheet(),
    );

class _AttachSourceSheet extends StatelessWidget {
  const _AttachSourceSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            Text(l10n.attachFrom, style: context.typography.title),
            _Source(
              AttachSource.files,
              l10n.sourceFiles,
              AppAssetsIcons.folder,
            ),
            _Source(
              AttachSource.gallery,
              l10n.sourceGallery,
              AppAssetsIcons.image,
            ),
            _Source(
              AttachSource.camera,
              l10n.sourceCamera,
              AppAssetsIcons.smartphone,
            ),
            Text(l10n.attachHelp, style: context.typography.caption),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

class _Source extends StatelessWidget {
  const _Source(this.source, this.label, this.iconPath);

  final AttachSource source;
  final String label;
  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => Navigator.of(context).pop(source),
      icon: AppIcon(iconPath),
      label: Text(label),
    );
  }
}
