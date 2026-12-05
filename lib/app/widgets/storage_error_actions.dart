import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/style/app_dimensions.dart';

class StorageErrorActions extends StatelessWidget {
  const StorageErrorActions({
    super.key,
    required this.onRetry,
    required this.onReset,
  });

  final VoidCallback onRetry;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
        OutlinedButton(onPressed: onReset, child: Text(l10n.resetApp)),
      ],
    );
  }
}
