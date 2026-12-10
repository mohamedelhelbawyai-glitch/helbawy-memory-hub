import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// A goal's progress as a bar with its percent. Mirrors in right to left.
class GoalProgressBar extends StatelessWidget {
  const GoalProgressBar(this.progress, {super.key});

  /// Whole percent, 0 to 100.
  final int progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: progress / 100,
            minHeight: AppSizes.progressHeight,
          ),
        ),
        Text(
          AppLocalizations.of(context).goalPercent(progress),
          style: context.typography.caption,
        ),
      ],
    );
  }
}
