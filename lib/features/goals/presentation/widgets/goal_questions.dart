import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

/// Asks whether a goal at 100% is done. Dismissing it means not now.
Future<bool> askToMarkDone(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showConfirm(
    context,
    title: l10n.goalDoneQuestionTitle,
    body: l10n.goalDoneQuestionBody,
    confirmLabel: l10n.goalMarkDone,
    cancelLabel: l10n.goalNotNow,
  );
}

/// Asks whether to save a target date that has passed. Dismissing it keeps
/// the form open to change the date.
Future<bool> askToSavePastDate(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showConfirm(
    context,
    title: l10n.goalPastDateTitle,
    body: l10n.goalPastDateBody,
    confirmLabel: l10n.goalPastDateSave,
    cancelLabel: l10n.goalPastDateChange,
  );
}
