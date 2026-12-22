import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../utils/assets/app_assets_icons.dart';

/// Shown before anything is typed: what can be found.
class SearchHint extends StatelessWidget {
  const SearchHint({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.search,
      title: l10n.searchHintTitle,
      description: l10n.searchHintBody,
    );
  }
}
