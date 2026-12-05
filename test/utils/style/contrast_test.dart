import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/utils/style/app_palette.dart';

/// WCAG 2.1 contrast ratio of two opaque colors.
double _contrast(Color first, Color second) {
  final one = first.computeLuminance();
  final two = second.computeLuminance();
  return (max(one, two) + 0.05) / (min(one, two) + 0.05);
}

void main() {
  for (final palette in [AppPalette.light, AppPalette.dark]) {
    final name = palette.brightness.name;
    final surfaces = [palette.background, palette.card, palette.popover];

    test('$name text meets 4.5:1 on every surface', () {
      for (final text in [
        palette.foreground,
        palette.mutedForeground,
        palette.destructive,
      ]) {
        for (final surface in surfaces) {
          expect(_contrast(text, surface), greaterThanOrEqualTo(4.5));
        }
      }
    });

    test('$name button labels meet 4.5:1', () {
      expect(
        _contrast(palette.primaryForeground, palette.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.destructiveForeground, palette.destructive),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('$name control outlines meet 3:1', () {
      for (final surface in surfaces) {
        expect(_contrast(palette.input, surface), greaterThanOrEqualTo(3));
      }
    });
  }
}
