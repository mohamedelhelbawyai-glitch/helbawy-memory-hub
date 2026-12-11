import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';

/// Stars or unstars a skill. Tapping it never opens the skill.
class SkillFavoriteButton extends StatelessWidget {
  const SkillFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: isFavorite ? l10n.skillFavoriteRemove : l10n.skillFavoriteAdd,
      constraints: const BoxConstraints(
        minWidth: AppSizes.touchTarget,
        minHeight: AppSizes.touchTarget,
      ),
      icon: AppIcon(
        isFavorite ? AppAssetsIcons.starFilled : AppAssetsIcons.star,
      ),
    );
  }
}
