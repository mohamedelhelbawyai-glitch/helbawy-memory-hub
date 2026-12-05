import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/logo_mark.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';

class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.appBarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasLock = context.select<AppLockBloc, bool>(
      (bloc) => switch (bloc.state) {
        AppLockLoadedState(:final isEnabled) => isEnabled,
        _ => false,
      },
    );
    return AppBar(
      title: Row(
        spacing: AppSpacing.s12,
        children: [
          const LogoMark(),
          Flexible(child: Text(l10n.appTitle)),
        ],
      ),
      actions: [
        if (hasLock)
          IconButton(
            tooltip: l10n.lockNow,
            onPressed: () =>
                context.read<AppLockBloc>().add(const AppLockLockNowEvent()),
            icon: const AppIcon(AppAssetsIcons.lock),
          ),
      ],
    );
  }
}
