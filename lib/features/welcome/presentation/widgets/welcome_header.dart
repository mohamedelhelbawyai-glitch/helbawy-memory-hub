import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/logo_mark.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../bloc/welcome_cubit.dart';
import 'welcome_step_indicator.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key, required this.step});

  final WelcomeStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = context.colors.mutedForeground;
    final (title, body) = switch (step) {
      WelcomeStep.language => (l10n.wLangTitle, l10n.wLangBody),
      WelcomeStep.theme => (l10n.wThemeTitle, l10n.wThemeBody),
      WelcomeStep.appLock => (l10n.wLockTitle, l10n.wLockBody),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s16,
      children: [
        Row(
          children: [
            LogoMark(size: AppSizes.logoLarge, semanticLabel: l10n.appTitle),
            const SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Text(
                l10n.welcomeStep(step.index + 1, WelcomeStep.values.length),
                textAlign: TextAlign.end,
                style: context.typography.caption.copyWith(color: muted),
              ),
            ),
          ],
        ),
        WelcomeStepIndicator(step: step),
        Semantics(
          header: true,
          child: Text(title, style: context.typography.h3),
        ),
        Text(body, style: context.typography.bodySmall.copyWith(color: muted)),
      ],
    );
  }
}
