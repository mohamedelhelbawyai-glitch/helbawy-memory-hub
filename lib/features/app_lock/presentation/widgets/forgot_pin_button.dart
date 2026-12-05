import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

class ForgotPinButton extends StatelessWidget {
  const ForgotPinButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextButton(
      onPressed: () async {
        final bloc = context.read<AppLockBloc>();
        final isConfirmed = await showDestructiveConfirm(
          context,
          title: l10n.forgotTitle,
          body: l10n.forgotBody,
          confirmLabel: l10n.forgotConfirm,
        );
        if (isConfirmed) bloc.add(const AppLockEraseEvent());
      },
      child: Text(l10n.forgotPin),
    );
  }
}
