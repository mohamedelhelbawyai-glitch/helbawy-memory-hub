import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/layout/app_navigation_bar.dart';
import '../../utils/assets/app_assets_icons.dart';
import '../widgets/add_entry_sheet.dart';

/// The bottom tabs: Home, Add (opens the add sheet) and Settings.
class ShellPage extends StatelessWidget {
  const ShellPage({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _homeTab = 0;
  static const _addTab = 1;
  static const _settingsTab = 2;

  /// Branch order in the router: Home, then Settings. Add is not a branch.
  static const _homeBranch = 0;
  static const _settingsBranch = 1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: shell.currentIndex == _settingsBranch
            ? _settingsTab
            : _homeTab,
        onSelected: (tab) => _onTabSelected(context, tab),
        items: [
          AppNavigationItem(
            iconPath: AppAssetsIcons.house,
            label: l10n.tabHome,
          ),
          AppNavigationItem(iconPath: AppAssetsIcons.plus, label: l10n.tabAdd),
          AppNavigationItem(
            iconPath: AppAssetsIcons.slidersVertical,
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }

  void _onTabSelected(BuildContext context, int tab) {
    switch (tab) {
      case _addTab:
        showAddEntrySheet(context);
      case _settingsTab:
        shell.goBranch(_settingsBranch);
      default:
        shell.goBranch(_homeBranch);
    }
  }
}
