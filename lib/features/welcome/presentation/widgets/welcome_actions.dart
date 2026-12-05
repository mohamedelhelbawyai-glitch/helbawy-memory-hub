import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/settings/settings_cubit.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/welcome_cubit.dart';

/// Back, Next, and "Get started" on the last step.
class WelcomeActions extends StatelessWidget {
  const WelcomeActions({super.key, required this.step});

  final WelcomeStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final welcome = context.read<WelcomeCubit>();
    return Row(
      spacing: AppSpacing.s12,
      children: [
        if (!step.isFirst)
          Flexible(
            child: OutlinedButton(
              onPressed: welcome.back,
              child: Text(l10n.back),
            ),
          ),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: step.isLast
                ? context.read<SettingsCubit>().finishWelcome
                : welcome.next,
            child: Text(
              step.isLast ? l10n.wStart : l10n.next,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
