import 'app_dimensions.dart';

/// Breakpoints and page measures.
abstract final class AppLayout {
  static const double breakpointSmall = 640;
  static const double breakpointMedium = 768;
  static const double breakpointLarge = 1024;
  static const double breakpointExtraLarge = 1280;

  static const double maxContentWidth = 1200;

  /// Longest comfortable line of reading text, about 70 characters.
  static const double maxReadingWidth = 640;

  /// Horizontal page padding for a screen of [width].
  static double gutterFor(double width) {
    if (width >= breakpointExtraLarge) return 40;
    if (width >= breakpointMedium) return AppSpacing.s24;
    return AppSpacing.s16;
  }
}
