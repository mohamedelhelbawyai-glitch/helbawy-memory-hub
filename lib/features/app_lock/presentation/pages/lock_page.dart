import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../bloc/pin_entry_bloc.dart';
import '../widgets/biometric_auto_prompt.dart';
import '../widgets/current_pin_view.dart';
import '../widgets/forgot_pin_button.dart';

/// Expects a [PinEntryBloc] above it. Only unlocking or resetting leaves it.
class LockPage extends StatelessWidget {
  const LockPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      child: BlocListener<PinEntryBloc, PinEntryState>(
        listenWhen: (before, after) => !before.isVerified && after.isVerified,
        listener: (context, _) =>
            context.read<AppLockBloc>().add(const AppLockUnlockEvent()),
        child: BiometricAutoPrompt(
          child: CurrentPinView(
            title: l10n.pinEnter,
            description: l10n.lockDesc,
            footer: const ForgotPinButton(),
          ),
        ),
      ),
    );
  }
}
