import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme/button_themes.dart';
import '../../../../utils/style/theme_context.dart';

/// Completes with true only when the owner chooses to lose the changes.
Future<bool> showDiscardChangesDialog(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => const _DiscardChangesDialog(),
    ) ??
    false;

class _DiscardChangesDialog extends StatelessWidget {
  const _DiscardChangesDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.discardTitle),
      content: Text(l10n.discardBody),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.keepEditing),
            ),
            OutlinedButton(
              style: AppButtonStyles.destructive(
                context.colors,
                context.typography,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.discard),
            ),
          ],
        ),
      ],
    );
  }
}
