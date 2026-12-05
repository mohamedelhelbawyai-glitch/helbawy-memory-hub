import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/pin_entry_bloc.dart';
import 'pin_entry_message.dart';
import 'pin_keypad.dart';
import 'pin_screen_layout.dart';

/// The keypad bound to the [PinEntryBloc] above it.
class CurrentPinView extends StatelessWidget {
  const CurrentPinView({
    super.key,
    required this.title,
    required this.description,
    required this.footer,
  });

  final String title;
  final String description;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PinEntryBloc, PinEntryState>(
      builder: (context, state) {
        final bloc = context.read<PinEntryBloc>();
        return PinScreenLayout(
          title: title,
          description: description,
          filledCount: state.digits.length,
          message: pinEntryMessage(l10n, state),
          keypad: PinKeypad(
            isEnabled: state.acceptsInput,
            onDigit: (digit) => bloc.add(PinEntryDigitEvent(digit)),
            onDelete: () => bloc.add(const PinEntryDeleteEvent()),
            onBiometric: state.isBiometricOffered
                ? () => bloc.add(PinEntryBiometricEvent(l10n.bioHelp))
                : null,
          ),
          footer: state.isReady || state.problem == null
              ? footer
              : Column(
                  children: [
                    OutlinedButton(
                      onPressed: () => bloc.add(const PinEntryStartEvent()),
                      child: Text(l10n.retry),
                    ),
                    footer,
                  ],
                ),
        );
      },
    );
  }
}
