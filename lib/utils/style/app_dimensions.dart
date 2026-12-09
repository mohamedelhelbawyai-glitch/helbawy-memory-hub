import 'package:flutter/widgets.dart';

/// The 4px spacing scale.
abstract final class AppSpacing {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
  static const double s64 = 64;
  static const double s96 = 96;
  static const double s128 = 128;
}

/// The only radii of the design system.
abstract final class AppRadius {
  /// Badges, tags, tooltips and checkboxes.
  static const double small = 4;

  /// Buttons, inputs, cards and overlays.
  static const double medium = 6;
  static const double full = 9999;

  static const BorderRadius smallAll = BorderRadius.all(Radius.circular(small));
  static const BorderRadius mediumAll = BorderRadius.all(
    Radius.circular(medium),
  );
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

/// Fixed component sizes of the mobile design.
abstract final class AppSizes {
  static const double borderWidth = 1;
  static const double focusBorderWidth = 2;

  /// Icons inside buttons, rows and badges.
  static const double iconSmall = 16;

  /// Icons that stand alone, including the navigation bar.
  static const double icon = 20;

  static const double touchTarget = 44;
  static const double largeControlHeight = 48;
  static const double appBarHeight = 56;
  static const double navigationBarHeight = 64;
  static const double listRowMinHeight = 64;
  static const double badgeHeight = 24;
  static const double progressHeight = 4;
  static const double emptyStateIconBox = 40;
  static const double logoSmall = 28;
  static const double logoLarge = 56;
  static const double pinDot = 12;
  static const double pinKeyHeight = 56;
  static const double pinKeypadWidth = 280;
  static const double stepDotWidth = 24;
  static const double fileTileWidth = 44;
  static const double fileTileHeight = 56;
  static const double filePreviewHeight = 188;
  static const double swipeActionWidth = 88;
  static const double undoLineHeight = 3;
  static const double notePreviewMinHeight = 140;
}
