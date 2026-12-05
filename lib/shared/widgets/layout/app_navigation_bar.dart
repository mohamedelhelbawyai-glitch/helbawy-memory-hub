import 'package:flutter/material.dart';

import '../../../utils/style/theme_context.dart';
import '../app_icon.dart';

/// One tab of [AppNavigationBar].
class AppNavigationItem {
  const AppNavigationItem({required this.iconPath, required this.label});

  final String iconPath;
  final String label;
}

/// The bottom tab bar, separated from the page by a border instead of a shadow.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: AppIcon(item.iconPath),
              label: item.label,
            ),
        ],
      ),
    );
  }
}
