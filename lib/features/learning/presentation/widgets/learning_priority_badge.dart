import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../domain/entities/learning_priority.dart';
import 'learning_labels.dart';

/// Priority badge: High → warning, Medium → outline, Low → neutral.
class LearningPriorityBadge extends StatelessWidget {
  const LearningPriorityBadge(this.priority, {super.key});

  final LearningPriority priority;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBadge(
      learningPriorityLabel(l10n, priority),
      variant: switch (priority) {
        LearningPriority.high => AppBadgeVariant.warning,
        LearningPriority.medium => AppBadgeVariant.outline,
        LearningPriority.low => AppBadgeVariant.neutral,
      },
    );
  }
}
