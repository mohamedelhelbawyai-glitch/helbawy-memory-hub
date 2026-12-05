import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../l10n/generated/app_localizations.dart';
import '../blocs/app_lock/app_lock_bloc.dart';
import 'switch_setting.dart';

/// Turning the lock on or off always goes through a PIN screen, which
/// [onChangeRequested] opens.
class AppLockSwitch extends StatelessWidget {
  const AppLockSwitch({
    super.key,
    required this.state,
    required this.onChangeRequested,
  });

  final AppLockLoadedState state;
  final ValueChanged<bool> onChangeRequested;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SwitchSetting(
      title: l10n.appLock,
      description: l10n.appLockHelp,
      value: state.isEnabled,
      onChanged: onChangeRequested,
    );
  }
}

class BiometricSwitch extends StatelessWidget {
  const BiometricSwitch({super.key, required this.state});

  final AppLockLoadedState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canChange = state.isEnabled && state.isBiometricAvailable;
    final description = !state.isBiometricAvailable
        ? l10n.bioUnavailable
        : !state.isEnabled
        ? l10n.bioNeedsPin
        : l10n.bioHelp;

    return SwitchSetting(
      title: l10n.biometric,
      description: description,
      value: state.isBiometricOn,
      onChanged: canChange
          ? (isEnabled) => context.read<AppLockBloc>().add(
              AppLockBiometricToggleEvent(
                isEnabled: isEnabled,
                reason: l10n.bioHelp,
              ),
            )
          : null,
    );
  }
}
