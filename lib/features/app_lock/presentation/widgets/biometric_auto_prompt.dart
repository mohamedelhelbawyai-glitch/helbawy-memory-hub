import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../bloc/pin_entry_bloc.dart';

/// Opens the biometric prompt once each time the lock screen comes into view.
///
/// Cancelling the prompt does not hide the app, so it does not reopen.
class BiometricAutoPrompt extends StatefulWidget {
  const BiometricAutoPrompt({super.key, required this.child});

  final Widget child;

  @override
  State<BiometricAutoPrompt> createState() => _BiometricAutoPromptState();
}

class _BiometricAutoPromptState extends State<BiometricAutoPrompt> {
  late final AppLifecycleListener _lifecycle;
  bool _isDue = true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _isDue = true,
      onResume: () => _promptIfDue(context.read<PinEntryBloc>().state),
    );
  }

  void _promptIfDue(PinEntryState state) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final isInView =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (!_isDue || !isInView || !state.isReady) return;
    _isDue = false;
    context.read<PinEntryBloc>().add(
      PinEntryBiometricEvent(AppLocalizations.of(context).bioHelp),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PinEntryBloc, PinEntryState>(
      listenWhen: (before, after) => !before.isReady && after.isReady,
      listener: (_, state) => _promptIfDue(state),
      child: widget.child,
    );
  }
}
