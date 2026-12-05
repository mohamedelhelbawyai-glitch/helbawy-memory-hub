import 'package:flutter/material.dart';

import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../bloc/welcome_cubit.dart';

/// Progress through the steps, filling in reading direction.
class WelcomeStepIndicator extends StatelessWidget {
  const WelcomeStepIndicator({super.key, required this.step});

  final WelcomeStep step;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return ExcludeSemantics(
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          for (final each in WelcomeStep.values)
            Container(
              width: AppSizes.stepDotWidth,
              height: AppSizes.progressHeight,
              decoration: BoxDecoration(
                borderRadius: AppRadius.fullAll,
                color: each.index <= step.index
                    ? palette.foreground
                    : palette.borderStrong,
              ),
            ),
        ],
      ),
    );
  }
}
