import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_typography.dart';

/// Shortcuts to the design tokens of the current theme.
extension ThemeContext on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;

  AppTypography get typography => Theme.of(this).extension<AppTypography>()!;
}
