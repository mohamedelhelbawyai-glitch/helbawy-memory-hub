import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../bloc/goal_deletion_cubit.dart';

/// Asks once, then deletes the goal. Completes with whether it was deleted.
Future<bool> deleteGoalAfterConfirming(BuildContext context, int goalId) async {
  final l10n = AppLocalizations.of(context);
  final deletion = context.read<GoalDeletionCubit>();
  final isConfirmed = await showDestructiveConfirm(
    context,
    title: l10n.deleteTitle,
    body: l10n.deleteBody,
    confirmLabel: l10n.deleteConfirm,
  );
  return isConfirmed && await deletion.delete(goalId);
}
