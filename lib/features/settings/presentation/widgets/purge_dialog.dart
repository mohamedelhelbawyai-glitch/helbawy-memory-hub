import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

/// Asks before erasing an entry for good. Completes with whether to go ahead.
Future<bool> confirmPurge(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDestructiveConfirm(
    context,
    title: l10n.purgeTitle,
    body: l10n.purgeBody,
    confirmLabel: l10n.purgeAction,
  );
}
