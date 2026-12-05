import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import 'certificate_card.dart';

/// A save refused because the device is out of storage.
class StorageFullBanner extends StatelessWidget {
  const StorageFullBanner({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.colors;
    return Semantics(
      liveRegion: true,
      child: CertificateCard(
        borderColor: palette.destructive,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            AppIcon(AppAssetsIcons.triangleAlert, color: palette.destructive),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s8,
                children: [
                  Text(l10n.storageFullTitle, style: context.typography.title),
                  Text(
                    l10n.storageFullBody,
                    style: context.typography.bodySmall,
                  ),
                  OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
