import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// The way into the notes, with how many there are.
class HomeNotesRow extends StatelessWidget {
  const HomeNotesRow({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        onTap: () => context.go(AppRoutes.notes),
        leading: const AppIcon(AppAssetsIcons.notebookPen),
        title: Text(l10n.notesTitle, style: context.typography.body),
        subtitle: Text(
          l10n.itemCount(count),
          style: context.typography.caption,
        ),
        trailing: const AppIcon(AppAssetsIcons.chevronRight),
      ),
    );
  }
}
