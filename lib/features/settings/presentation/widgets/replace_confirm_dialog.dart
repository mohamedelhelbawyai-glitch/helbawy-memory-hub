import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

/// Asks before Replace all data erases the device. Completes with whether to
/// go ahead.
Future<bool> confirmReplace(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDestructiveConfirm(
    context,
    title: l10n.replaceTitle,
    body: l10n.replaceBody,
    confirmLabel: l10n.replaceConfirm,
  );
}
