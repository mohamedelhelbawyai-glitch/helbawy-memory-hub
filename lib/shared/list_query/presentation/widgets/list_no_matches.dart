import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../widgets/app_empty_state.dart';

/// The search and filters match nothing in a list that has entries.
class ListNoMatches extends StatelessWidget {
  const ListNoMatches({super.key, required this.onClearAll});

  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.searchX,
      title: l10n.listNoMatchesTitle,
      description: l10n.listNoMatchesBody,
      action: OutlinedButton(
        onPressed: onClearAll,
        child: Text(l10n.listClearAll),
      ),
    );
  }
}
