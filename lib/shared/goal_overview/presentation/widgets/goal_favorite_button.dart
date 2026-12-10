import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../widgets/app_icon.dart';

/// Stars or unstars a goal. Tapping it never opens the goal.
class GoalFavoriteButton extends StatelessWidget {
  const GoalFavoriteButton({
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
      tooltip: isFavorite ? l10n.goalFavoriteRemove : l10n.goalFavoriteAdd,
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
