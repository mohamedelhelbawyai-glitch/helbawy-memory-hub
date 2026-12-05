import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../bloc/pin_setup_bloc.dart';
import '../widgets/pin_keypad.dart';
import '../widgets/pin_screen_layout.dart';
import '../widgets/when_current.dart';

/// Closes once the new PIN is saved. Expects a [PinSetupBloc] above.
class PinSetupPage extends StatelessWidget {
  const PinSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<PinSetupBloc, PinSetupState>(
      listenWhen: (before, after) => !before.isSaved && after.isSaved,
      listener: (context, _) {
        context.read<AppLockBloc>().add(const AppLockRefreshEvent());
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.toastPinB)));
      },
      builder: (context, state) {
        final bloc = context.read<PinSetupBloc>();
        final layout = PinScreenLayout(
          title: switch (state.stage) {
            PinSetupStage.choose => l10n.pinNew,
            PinSetupStage.confirm => l10n.pinConfirm,
          },
          description: l10n.pinSetupDesc,
          filledCount: state.digits.length,
          message: switch (state.problem) {
            PinSetupProblem.mismatch => l10n.pinMismatch,
            PinSetupProblem.couldNotSave => l10n.couldNotSave,
            null => null,
          },
          keypad: PinKeypad(
            isEnabled: state.acceptsInput,
            onDigit: (digit) => bloc.add(PinSetupDigitEvent(digit)),
            onDelete: () => bloc.add(const PinSetupDeleteEvent()),
          ),
          footer: TextButton(
            // A save under way cannot be taken back.
            onPressed: state.isSaving ? null : context.pop,
            child: Text(l10n.cancel),
          ),
        );
        return PopScope(
          canPop: !state.isSaving,
          child: WhenCurrent(
            isDue: state.isSaved,
            onDue: context.pop,
            child: layout,
          ),
        );
      },
    );
  }
}
