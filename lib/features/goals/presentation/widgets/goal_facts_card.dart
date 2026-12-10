import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/goal_overview/domain/entities/goal_due.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/goal.dart';

/// Area and target date, with how the date stands today.
class GoalFactsCard extends StatelessWidget {
  const GoalFactsCard({super.key, required this.goal, required this.today});

  final Goal goal;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final area = goal.area;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          LabelledSection(
            label: l10n.fieldArea,
            child: Text(
              area ?? l10n.goalNoValue,
              textDirection: area == null ? null : typedTextDirection(area),
              style: context.typography.body,
            ),
          ),
          const Divider(),
          LabelledSection(
            label: l10n.fieldTargetDate,
            child: Text(
              _targetDate(context, l10n),
              style: context.typography.body,
            ),
          ),
        ],
      ),
    );
  }

  String _targetDate(BuildContext context, AppLocalizations l10n) {
    final date = goal.targetDate;
    if (date == null) return l10n.goalNoValue;
    final shown = formatShortDate(context, date);
    final due = GoalDue.of(status: goal.status, targetDate: date, today: today);
    return switch (due) {
      null => shown,
      GoalDueToday() => l10n.goalTargetDateLine(shown, l10n.goalDueToday),
      GoalDaysLeft(:final days) => l10n.goalTargetDateLine(
        shown,
        l10n.goalDaysLeft(days),
      ),
      GoalOverdue(:final days) => l10n.goalTargetDateLine(
        shown,
        l10n.goalOverdueBy(days),
      ),
    };
  }
}
