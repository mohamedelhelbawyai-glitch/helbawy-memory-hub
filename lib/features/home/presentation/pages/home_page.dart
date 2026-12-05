import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../widgets/home_app_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: const HomeAppBar(),
      children: [
        CommandHeader(
          command: 'ls ~/memory',
          title: l10n.homeTitle,
          subtitle: l10n.tagline,
        ),
        AppEmptyState(
          iconPath: AppAssetsIcons.inbox,
          command: r'$ ls ~/memory → 0',
          title: l10n.homeEmptyTitle,
          description: l10n.homeEmptyBody,
        ),
      ],
    );
  }
}
