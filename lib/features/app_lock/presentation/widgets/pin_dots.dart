import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../bloc/pin_entry_bloc.dart' show pinLength;

/// How many digits have been entered. Fills in reading direction.
class PinDots extends StatelessWidget {
  const PinDots({super.key, required this.filledCount});

  final int filledCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Semantics(
      label: AppLocalizations.of(context).pinProgress(filledCount, pinLength),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s16,
        children: [
          for (var index = 0; index < pinLength; index++)
            Container(
              width: AppSizes.pinDot,
              height: AppSizes.pinDot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: index < filledCount ? palette.foreground : null,
                border: Border.all(color: palette.input),
              ),
            ),
        ],
      ),
    );
  }
}
