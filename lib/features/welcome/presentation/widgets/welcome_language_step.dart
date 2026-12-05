import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/settings/settings_cubit.dart';
import '../../../../shared/preferences/domain/entities/app_preferences.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../../shared/widgets/preference_labels.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';

class WelcomeLanguageStep extends StatelessWidget {
  const WelcomeLanguageStep({super.key, required this.selected});

  final LanguagePreference selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      spacing: AppSpacing.s12,
      children: [
        for (final language in LanguagePreference.values)
          OptionRow(
            label: l10n.languageName(language),
            iconPath: language == LanguagePreference.system
                ? AppAssetsIcons.smartphone
                : AppAssetsIcons.languages,
            description: language == LanguagePreference.system
                ? context.followingPhoneLanguage
                : null,
            isSelected: language == selected,
            onTap: () => context.read<SettingsCubit>().setLanguage(language),
          ),
      ],
    );
  }
}
