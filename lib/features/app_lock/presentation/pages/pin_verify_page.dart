import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../bloc/pin_entry_bloc.dart';
import '../widgets/current_pin_view.dart';
import '../widgets/when_current.dart';

/// Asks for the current PIN or a biometric, then does what [purpose] names.
/// Expects a [PinEntryBloc] above it.
///
/// It acts itself rather than returning a result: the router drops the result
/// of a pushed route whenever it refreshes.
class PinVerifyPage extends StatelessWidget {
  const PinVerifyPage({super.key, required this.purpose});

  final PinPurpose purpose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocSelector<PinEntryBloc, PinEntryState, bool>(
      selector: (state) => state.isVerified,
      builder: (context, isVerified) => WhenCurrent(
        isDue: isVerified,
        onDue: () => _proceed(context),
        child: CurrentPinView(
          title: l10n.pinCurrent,
          description: switch (purpose) {
            PinPurpose.turnOff => l10n.pinCurrentOff,
            PinPurpose.change => l10n.pinCurrentChange,
          },
          footer: TextButton(onPressed: context.pop, child: Text(l10n.cancel)),
        ),
      ),
    );
  }

  void _proceed(BuildContext context) {
    switch (purpose) {
      case PinPurpose.turnOff:
        context.read<AppLockBloc>().add(const AppLockDisableEvent());
        context.pop();
      case PinPurpose.change:
        context.pushReplacement(AppRoutes.pinSetup);
    }
  }
}
