import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/backup/domain/entities/backup_password_problem.dart';
import '../../../../shared/widgets/app_text_input.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// The new backup password, typed twice, with the warning that it cannot be
/// recovered. [problem] is only given once it should be shown.
class BackupPasswordFields extends StatelessWidget {
  const BackupPasswordFields({
    super.key,
    required this.problem,
    required this.onPasswordChanged,
    required this.onConfirmationChanged,
  });

  final BackupPasswordProblem? problem;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<String> onConfirmationChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        AppTextInput(
          label: l10n.fieldBackupPassword,
          isObscured: true,
          isLeftToRight: true,
          autofocus: true,
          error: problem == BackupPasswordProblem.tooShort
              ? l10n.passwordTooShort
              : null,
          onChanged: onPasswordChanged,
        ),
        AppTextInput(
          label: l10n.fieldBackupPasswordConfirm,
          isObscured: true,
          isLeftToRight: true,
          error: problem == BackupPasswordProblem.mismatch
              ? l10n.passwordsDiffer
              : null,
          onChanged: onConfirmationChanged,
        ),
        Text(
          l10n.passwordNoRecovery,
          style: context.typography.bodySmall.copyWith(
            color: context.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}
