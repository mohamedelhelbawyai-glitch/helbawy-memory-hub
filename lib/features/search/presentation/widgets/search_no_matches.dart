import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../utils/assets/app_assets_icons.dart';

/// The text matched nothing.
class SearchNoMatches extends StatelessWidget {
  const SearchNoMatches({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.searchX,
      title: l10n.listNoMatchesTitle,
      description: l10n.searchNoMatchesBody,
    );
  }
}
