import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// One tappable external resource link, displaying the URL without scheme.
class LearningResourceLinkRow extends StatelessWidget {
  const LearningResourceLinkRow({
    super.key,
    required this.link,
    required this.onOpen,
  });

  final String link;
  final VoidCallback onOpen;

  /// The address as shown, without `http://` or `https://`.
  static String displayOf(String link) =>
      link.replaceFirst(RegExp('^https?://', caseSensitive: false), '');

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      hint: AppLocalizations.of(context).linkOpen,
      child: AppCard(
        onTap: onOpen,
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            const AppIcon(AppAssetsIcons.link),
            Expanded(
              child: Text(
                displayOf(link),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: context.typography.body,
              ),
            ),
            const AppIcon(AppAssetsIcons.externalLink),
          ],
        ),
      ),
    );
  }
}
