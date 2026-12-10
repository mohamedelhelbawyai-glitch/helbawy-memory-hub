import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../widgets/app_badge.dart';
import '../../domain/entities/goal_status.dart';
import 'goal_status_label.dart';

extension GoalStatusStyle on GoalStatus {
  AppBadgeVariant get badgeVariant => switch (this) {
    GoalStatus.planned => AppBadgeVariant.neutral,
    GoalStatus.inProgress => AppBadgeVariant.outline,
    GoalStatus.done => AppBadgeVariant.success,
    GoalStatus.abandoned => AppBadgeVariant.neutral,
  };
}

class GoalStatusBadge extends StatelessWidget {
  const GoalStatusBadge(this.status, {super.key});

  final GoalStatus status;

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      goalStatusLabel(AppLocalizations.of(context), status),
      variant: status.badgeVariant,
    );
  }
}
