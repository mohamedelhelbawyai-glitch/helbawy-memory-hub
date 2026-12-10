import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../widgets/app_badge.dart';
import '../../domain/entities/goal_due.dart';

/// How near a goal's target date is: due today, days left, or overdue.
class GoalDueBadge extends StatelessWidget {
  const GoalDueBadge(this.due, {super.key});

  final GoalDue due;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (due) {
      GoalDueToday() => AppBadge(
        l10n.goalDueToday,
        variant: AppBadgeVariant.warning,
      ),
      GoalDaysLeft(:final days, :final isSoon) => AppBadge(
        l10n.goalDaysLeft(days),
        variant: isSoon ? AppBadgeVariant.warning : AppBadgeVariant.outline,
      ),
      GoalOverdue() => AppBadge(
        l10n.goalOverdue,
        variant: AppBadgeVariant.destructive,
      ),
    };
  }
}
