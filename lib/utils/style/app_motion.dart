import 'package:flutter/animation.dart';

/// Motion tokens: short ease-out changes, no bounces or slide-ins.
abstract final class AppMotion {
  /// Hover and color changes.
  static const Duration fast = Duration(milliseconds: 150);

  /// Theme and layout changes.
  static const Duration base = Duration(milliseconds: 200);

  /// The whole running-out line of an offer to undo.
  static const Duration undo = Duration(seconds: 5);

  static const Curve easeOut = Cubic(0, 0, 0.2, 1);
}
