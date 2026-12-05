import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../shared/blocs/settings/settings_cubit.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/layout/app_page.dart';
import '../../utils/assets/app_assets_icons.dart';
import '../widgets/storage_error_actions.dart';

/// Stored data cannot be read. The app stays closed until a retry or a reset.
class StorageErrorPage extends StatelessWidget {
  const StorageErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      children: [
        SafeArea(
          child: AppEmptyState(
            iconPath: AppAssetsIcons.triangleAlert,
            title: l10n.errTitle,
            description: l10n.errBody,
            action: StorageErrorActions(
              onRetry: () {
                context.read<SettingsCubit>().load();
                context.read<AppLockBloc>().add(const AppLockLoadEvent());
              },
              onReset: () async {
                final lock = context.read<AppLockBloc>();
                final isConfirmed = await showDestructiveConfirm(
                  context,
                  title: l10n.resetTitle,
                  body: l10n.resetBody,
                  confirmLabel: l10n.resetConfirm,
                );
                if (isConfirmed) lock.add(const AppLockEraseEvent());
              },
            ),
          ),
        ),
      ],
    );
  }
}
