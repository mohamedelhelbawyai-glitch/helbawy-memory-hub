import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_lock_flows.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/app_lock_switches.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

class WelcomeLockStep extends StatelessWidget {
  const WelcomeLockStep({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = context.colors.mutedForeground;
    return BlocBuilder<AppLockBloc, AppLockState>(
      builder: (context, state) {
        if (state is! AppLockLoadedState) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s12,
                  children: [
                    AppLockSwitch(
                      state: state,
                      onChangeRequested: (isEnabled) =>
                          context.requestAppLock(isEnabled: isEnabled),
                    ),
                    if (state.isEnabled) ...[
                      const Divider(),
                      Row(
                        spacing: AppSpacing.s8,
                        children: [
                          const AppIcon(
                            AppAssetsIcons.circleCheck,
                            size: AppSizes.iconSmall,
                          ),
                          Flexible(
                            child: Text(
                              l10n.wPinSet,
                              style: context.typography.caption,
                            ),
                          ),
                        ],
                      ),
                      BiometricSwitch(state: state),
                    ],
                  ],
                ),
              ),
            ),
            Text(
              l10n.wNoAccount,
              textAlign: TextAlign.center,
              style: context.typography.bodySmall.copyWith(color: muted),
            ),
          ],
        );
      },
    );
  }
}
