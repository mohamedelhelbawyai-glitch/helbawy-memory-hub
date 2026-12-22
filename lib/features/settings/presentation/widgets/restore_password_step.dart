import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_text_input.dart';
import '../../../../shared/widgets/inline_problem.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// Asks for the password of the chosen backup.
class RestorePasswordStep extends StatefulWidget {
  const RestorePasswordStep({
    super.key,
    required this.hasWrongPassword,
    required this.onSubmitted,
  });

  /// The last password did not open the backup.
  final bool hasWrongPassword;
  final ValueChanged<String> onSubmitted;

  @override
  State<RestorePasswordStep> createState() => _RestorePasswordStepState();
}

class _RestorePasswordStepState extends State<RestorePasswordStep> {
  String _password = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        Text(l10n.restorePasswordPrompt, style: context.typography.body),
        AppTextInput(
          label: l10n.fieldBackupPassword,
          isObscured: true,
          isLeftToRight: true,
          autofocus: true,
          onChanged: (text) => setState(() => _password = text),
        ),
        if (widget.hasWrongPassword) InlineProblem(l10n.restoreWrongPassword),
        FilledButton(
          onPressed: _password.isEmpty
              ? null
              : () => widget.onSubmitted(_password),
          child: Text(l10n.restoreOpen),
        ),
      ],
    );
  }
}
