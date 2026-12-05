import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';
import '../../../../shared/blocs/settings/settings_cubit.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/welcome_cubit.dart';
import '../widgets/welcome_actions.dart';
import '../widgets/welcome_header.dart';
import '../widgets/welcome_language_step.dart';
import '../widgets/welcome_lock_step.dart';
import '../widgets/welcome_theme_step.dart';

/// The first launch: language, theme and an optional lock. No account.
/// Expects a [WelcomeCubit] above it.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final step = context.watch<WelcomeCubit>().state;
    final settings = context.watch<SettingsCubit>().state;
    if (settings is! SettingsLoadedState) return const Scaffold();

    return BlocListener<AppLockBloc, AppLockState>(
      listenWhen: (before, after) =>
          before is AppLockLoadedState &&
          after is AppLockLoadedState &&
          after.eraseCount > before.eraseCount,
      listener: (context, _) => context.read<WelcomeCubit>().restart(),
      child: PopScope(
        canPop: step.isFirst,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.read<WelcomeCubit>().back();
        },
        child: AppPage(
          bottomBar: SafeArea(
            minimum: const EdgeInsets.all(AppSpacing.s16),
            child: WelcomeActions(step: step),
          ),
          children: [
            SafeArea(bottom: false, child: WelcomeHeader(step: step)),
            switch (step) {
              WelcomeStep.language => WelcomeLanguageStep(
                selected: settings.preferences.language,
              ),
              WelcomeStep.theme => WelcomeThemeStep(
                selected: settings.preferences.theme,
              ),
              WelcomeStep.appLock => const WelcomeLockStep(),
            },
          ],
        ),
      ),
    );
  }
}
