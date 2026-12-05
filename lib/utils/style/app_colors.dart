import 'package:flutter/material.dart';

/// The design system's neutral ramp and status hues.
///
/// Widgets should not use these directly: read the semantic tokens of
/// `AppPalette` with `context.colors`, so both themes keep working.
abstract final class AppColors {
  static const Color gray0 = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color gray100 = Color(0xFFF2F2F2);
  static const Color gray150 = Color(0xFFEDEDED);
  static const Color gray200 = Color(0xFFEAEAEA);
  static const Color gray300 = Color(0xFFD4D4D4);
  static const Color gray400 = Color(0xFFA1A1A1);
  static const Color gray500 = Color(0xFF8F8F8F);
  static const Color gray600 = Color(0xFF6B6B6B);
  static const Color gray700 = Color(0xFF666666);
  static const Color gray800 = Color(0xFF2E2E2E);
  static const Color gray850 = Color(0xFF1F1F1F);
  static const Color gray900 = Color(0xFF111111);
  static const Color gray950 = Color(0xFF0A0A0A);
  static const Color gray1000 = Color(0xFF000000);

  static const Color greenLight = Color(0xFF1F7A43);
  static const Color greenDark = Color(0xFF4FB873);
  static const Color amberLight = Color(0xFF8A6116);
  static const Color amberDark = Color(0xFFD1A35A);
  static const Color redLight = Color(0xFFB42C2C);
  static const Color redDark = Color(0xFFE06666);
}
