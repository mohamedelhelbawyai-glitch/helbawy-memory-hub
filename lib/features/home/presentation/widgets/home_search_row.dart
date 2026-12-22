import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// The way into Search, always shown at the top of Home.
class HomeSearchRow extends StatelessWidget {
  const HomeSearchRow({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.card,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: palette.border),
        borderRadius: AppRadius.mediumAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minTileHeight: AppSizes.listRowMinHeight,
        onTap: () => context.push(AppRoutes.search),
        leading: const AppIcon(AppAssetsIcons.search),
        title: Text(
          AppLocalizations.of(context).searchEntryRow,
          style: context.typography.body.copyWith(
            color: palette.mutedForeground,
          ),
        ),
      ),
    );
  }
}
