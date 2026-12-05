import 'package:flutter/material.dart';

import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../../../shared/widgets/logo_mark.dart';
import 'pin_dots.dart';

/// The shared arrangement of every PIN screen.
class PinScreenLayout extends StatelessWidget {
  const PinScreenLayout({
    super.key,
    required this.title,
    required this.description,
    required this.filledCount,
    required this.keypad,
    required this.footer,
    this.message,
  });

  final String title;
  final String description;
  final int filledCount;
  final Widget keypad;
  final Widget footer;

  /// An error or a running countdown.
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.s32),
            child: Column(
              spacing: AppSpacing.s16,
              children: [
                const LogoMark(size: AppSizes.logoLarge),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.typography.title,
                  ),
                ),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: context.typography.bodySmall.copyWith(
                    color: context.colors.mutedForeground,
                  ),
                ),
                PinDots(filledCount: filledCount),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    message ?? '',
                    textAlign: TextAlign.center,
                    style: context.typography.bodySmall.copyWith(
                      color: context.colors.destructive,
                    ),
                  ),
                ),
                keypad,
                footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
