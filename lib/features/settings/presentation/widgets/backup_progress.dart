import 'package:flutter/material.dart';

import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// Something is running: what it is, and a placeholder bar.
class BackupProgress extends StatelessWidget {
  const BackupProgress(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: message,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Text(message, style: context.typography.body),
          const ShimmerContainer(
            height: AppSizes.listRowMinHeight,
            width: double.infinity,
            borderRadius: AppRadius.medium,
          ),
        ],
      ),
    );
  }
}
