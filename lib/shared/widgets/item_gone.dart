import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/assets/app_assets_icons.dart';
import 'app_empty_state.dart';

class ItemGone extends StatelessWidget {
  const ItemGone({super.key, required this.backRoute});

  final String backRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.fileQuestion,
      title: l10n.goneTitle,
      description: l10n.goneBody,
      action: OutlinedButton(
        onPressed: () => context.go(backRoute),
        child: Text(l10n.backToList),
      ),
    );
  }
}
