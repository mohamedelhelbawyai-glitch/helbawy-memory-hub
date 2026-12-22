import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

/// Asks whether to turn a learned topic into a skill. Dismissing means not now.
Future<bool> askToAddAsSkill(BuildContext context, String title) {
  final l10n = AppLocalizations.of(context);
  return showConfirm(
    context,
    title: l10n.learningAddAsSkillTitle,
    body: l10n.learningAddAsSkillBody(title),
    confirmLabel: l10n.learningAddAsSkillAction,
    cancelLabel: l10n.learningNotNow,
  );
}
