import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/assets/app_assets_icons.dart';
import '../../utils/style/app_dimensions.dart';
import '../blocs/app_lock/app_lock_bloc.dart';
import 'app_empty_state.dart';
import 'confirm_dialog.dart';

/// Stored data cannot be read: try again, or reset the app after confirming.
class StoredDataError extends StatelessWidget {
  const StoredDataError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.triangleAlert,
      title: l10n.errTitle,
      description: l10n.errBody,
      action: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
          OutlinedButton(
            onPressed: () => _confirmReset(context),
            child: Text(l10n.resetApp),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final lock = context.read<AppLockBloc>();
    final isConfirmed = await showDestructiveConfirm(
      context,
      title: l10n.resetTitle,
      body: l10n.resetBody,
      confirmLabel: l10n.resetConfirm,
    );
    if (isConfirmed) lock.add(const AppLockEraseEvent());
  }
}
