import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/widgets/app_icon.dart';
import '../../assets/app_assets_icons.dart';
import '../app_dimensions.dart';
import '../app_palette.dart';
import '../app_typography.dart';

/// App bar, navigation bar, tabs and drawer.
ThemeData withNavigationThemes(
  ThemeData theme,
  AppPalette palette,
  AppTypography type,
) {
  Color itemColor(Set<WidgetState> states) =>
      states.contains(WidgetState.selected)
      ? palette.foreground
      : palette.mutedForeground;

  return theme.copyWith(
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (context) =>
          const AppIcon(AppAssetsIcons.chevronLeft),
      closeButtonIconBuilder: (context) => const AppIcon(AppAssetsIcons.x),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: palette.background,
      foregroundColor: palette.foreground,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: AppSizes.appBarHeight,
      titleSpacing: AppSpacing.s16,
      titleTextStyle: type.title,
      shape: Border(bottom: BorderSide(color: palette.border)),
      systemOverlayStyle: _systemOverlayStyle(palette),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: AppSizes.navigationBarHeight,
      backgroundColor: palette.background,
      elevation: 0,
      indicatorColor: Colors.transparent,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) =>
            IconThemeData(color: itemColor(states), size: AppSizes.icon),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => type.caption.copyWith(color: itemColor(states)),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          color: palette.foreground,
          width: AppSizes.focusBorderWidth,
        ),
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: palette.border,
      labelColor: palette.foreground,
      unselectedLabelColor: palette.mutedForeground,
      labelStyle: type.label,
      unselectedLabelStyle: type.label,
      overlayColor: WidgetStatePropertyAll(palette.cardHover),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: palette.popover,
      elevation: 0,
      scrimColor: palette.overlay,
      shape: const RoundedRectangleBorder(),
    ),
  );
}

SystemUiOverlayStyle _systemOverlayStyle(AppPalette palette) {
  final base = palette.brightness == Brightness.dark
      ? SystemUiOverlayStyle.light
      : SystemUiOverlayStyle.dark;
  return base.copyWith(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: palette.background,
  );
}
