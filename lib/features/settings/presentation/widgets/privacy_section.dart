import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_lock_flows.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../../../shared/widgets/app_lock_switches.dart';
import 'lock_after_row.dart';
import 'settings_card.dart';

class PrivacySection extends StatelessWidget {
  const PrivacySection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AppLockBloc, AppLockState>(
      builder: (context, state) {
        if (state is! AppLockLoadedState) return const SizedBox.shrink();
        return SettingsCard(
          caption: l10n.secPrivacy,
          children: [
            AppLockSwitch(
              state: state,
              onChangeRequested: (isEnabled) =>
                  context.requestAppLock(isEnabled: isEnabled),
            ),
            const Divider(),
            BiometricSwitch(state: state),
            const Divider(),
            LockAfterRow(state: state),
            if (state.isEnabled)
              OutlinedButton(
                onPressed: context.requestPinChange,
                child: Text(l10n.changePin),
              ),
          ],
        );
      },
    );
  }
}
