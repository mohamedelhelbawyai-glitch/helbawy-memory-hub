import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/blocs/settings/settings_cubit.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../widgets/appearance_section.dart';
import '../widgets/data_section.dart';
import '../widgets/privacy_section.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      children: [
        CommandHeader(
          command: 'cat settings.conf',
          title: l10n.settingsTitle,
          subtitle: l10n.settingsDesc,
        ),
        BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) => switch (state) {
            SettingsLoadedState(:final preferences) => AppearanceSection(
              preferences: preferences,
            ),
            _ => const SizedBox.shrink(),
          },
        ),
        const PrivacySection(),
        const DataSection(),
      ],
    );
  }
}
