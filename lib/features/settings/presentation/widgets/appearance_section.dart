import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/settings/settings_cubit.dart';
import '../../../../shared/preferences/domain/entities/app_preferences.dart';
import '../../../../shared/widgets/preference_labels.dart';
import 'choice_setting.dart';
import 'settings_card.dart';

class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key, required this.preferences});

  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = context.read<SettingsCubit>();
    return SettingsCard(
      caption: l10n.secAppearance,
      children: [
        ChoiceSetting<ThemePreference>(
          title: l10n.theme,
          values: ThemePreference.values,
          selected: preferences.theme,
          labelOf: l10n.themeName,
          onSelected: settings.setTheme,
          help: preferences.theme == ThemePreference.system
              ? context.followingPhoneTheme
              : null,
        ),
        const Divider(),
        ChoiceSetting<LanguagePreference>(
          title: l10n.language,
          values: LanguagePreference.values,
          selected: preferences.language,
          labelOf: l10n.languageName,
          onSelected: settings.setLanguage,
          help: preferences.language == LanguagePreference.system
              ? context.followingPhoneLanguage
              : null,
        ),
      ],
    );
  }
}
