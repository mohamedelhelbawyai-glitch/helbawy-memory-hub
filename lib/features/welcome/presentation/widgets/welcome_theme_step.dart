import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/settings/settings_cubit.dart';
import '../../../../shared/preferences/domain/entities/app_preferences.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../../shared/widgets/preference_labels.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';

class WelcomeThemeStep extends StatelessWidget {
  const WelcomeThemeStep({super.key, required this.selected});

  final ThemePreference selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      spacing: AppSpacing.s12,
      children: [
        for (final theme in ThemePreference.values)
          OptionRow(
            label: l10n.themeName(theme),
            iconPath: switch (theme) {
              ThemePreference.light => AppAssetsIcons.sun,
              ThemePreference.dark => AppAssetsIcons.moon,
              ThemePreference.system => AppAssetsIcons.monitor,
            },
            description: theme == ThemePreference.system
                ? context.followingPhoneTheme
                : null,
            isSelected: theme == selected,
            onTap: () => context.read<SettingsCubit>().setTheme(theme),
          ),
      ],
    );
  }
}
