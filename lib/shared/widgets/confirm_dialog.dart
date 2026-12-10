import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme/button_themes.dart';
import '../../utils/style/theme_context.dart';

/// Asks before something destructive. Completes with true only on confirmation.
Future<bool> showDestructiveConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (_) => _DestructiveConfirm(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
    ),
  );
  return isConfirmed ?? false;
}

class _DestructiveConfirm extends StatelessWidget {
  const _DestructiveConfirm({
    required this.title,
    required this.body,
    required this.confirmLabel,
  });

  final String title;
  final String body;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Text(body),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FilledButton(
              style: AppButtonStyles.destructive(
                context.colors,
                context.typography,
              ),
              onPressed: () => context.pop(true),
              child: Text(confirmLabel),
            ),
            OutlinedButton(
              onPressed: () => context.pop(false),
              child: Text(AppLocalizations.of(context).cancel),
            ),
          ],
        ),
      ],
    );
  }
}

/// Asks the owner to confirm a non-destructive choice. Completes with true
/// only on confirmation; cancelling or dismissing completes with false.
Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (_) => _Confirm(
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
    ),
  );
  return isConfirmed ?? false;
}

class _Confirm extends StatelessWidget {
  const _Confirm({
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final String title;
  final String body;
  final String confirmLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Text(body),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirmLabel),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(cancelLabel),
            ),
          ],
        ),
      ],
    );
  }
}
