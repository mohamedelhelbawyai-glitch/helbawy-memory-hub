import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/pin_entry_bloc.dart';

/// The line under the dots on a screen that asks for the current PIN.
String? pinEntryMessage(AppLocalizations l10n, PinEntryState state) {
  if (state.isWaiting) return l10n.lockedOut(_countdown(state.remainingWait));
  return switch (state.problem) {
    PinEntryProblem.wrongPin =>
      '${l10n.pinWrong} ${l10n.triesLeft(state.triesLeft)}',
    PinEntryProblem.biometricFailed => l10n.bioFailed,
    PinEntryProblem.couldNotCheck => l10n.errBody,
    null => null,
  };
}

/// `mm:ss`, rounded up so it never shows 00:00 while still waiting.
String _countdown(Duration remaining) {
  final seconds = (remaining.inMilliseconds / 1000).ceil();
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(seconds ~/ 60)}:${twoDigits(seconds % 60)}';
}
