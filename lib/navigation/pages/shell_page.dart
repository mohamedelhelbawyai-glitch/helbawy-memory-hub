import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/layout/app_navigation_bar.dart';
import '../../utils/assets/app_assets_icons.dart';

/// The bottom tabs around Home and Settings.
class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: shell.currentIndex,
        onSelected: shell.goBranch,
        items: [
          AppNavigationItem(
            iconPath: AppAssetsIcons.house,
            label: l10n.tabHome,
          ),
          AppNavigationItem(
            iconPath: AppAssetsIcons.slidersVertical,
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }
}
