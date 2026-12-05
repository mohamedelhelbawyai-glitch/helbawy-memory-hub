import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

/// Confirms that changes are stored. Colors come from the snack bar theme.
SnackBar savedSnackBar(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return SnackBar(
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(l10n.savedTitle), Text(l10n.savedBody)],
    ),
  );
}
