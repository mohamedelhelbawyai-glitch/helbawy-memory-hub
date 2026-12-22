import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../../../shared/goal_overview/presentation/widgets/goal_status_badge.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../shared/widgets/open_tag_pill.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/goal.dart';
import 'goal_facts_card.dart';
import 'goal_milestone_checklist.dart';
import 'goal_progress_section.dart';

/// Everything about one goal; empty tags, milestones and why it matters
/// are left out.
class GoalDetailView extends StatelessWidget {
  const GoalDetailView({
    super.key,
    required this.goal,
    required this.today,
    required this.onProgressSet,
    required this.onMilestoneDone,
  });

  final Goal goal;
  final DateTime today;
  final ValueChanged<double> onProgressSet;
  final void Function(int milestoneId, {required bool isDone}) onMilestoneDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final whyItMatters = goal.whyItMatters;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GoalStatusBadge(goal.status),
            SectionCaption(l10n.goalsTitle),
          ],
        ),
        Text(
          goal.title,
          textDirection: typedTextDirection(goal.title),
          style: context.typography.h2,
        ),
        if (goal.tags.isNotEmpty)
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [for (final tag in goal.tags) OpenTagPill(tag)],
          ),
        GoalFactsCard(goal: goal, today: today),
        GoalProgressSection(goal: goal, onProgressSet: onProgressSet),
        if (goal.status == GoalStatus.done)
          Row(
            spacing: AppSpacing.s8,
            children: [
              AppIcon(
                AppAssetsIcons.circleCheck,
                size: AppSizes.iconSmall,
                color: context.colors.success,
              ),
              Flexible(
                child: Text(
                  l10n.goalReached,
                  style: context.typography.label.copyWith(
                    color: context.colors.success,
                  ),
                ),
              ),
            ],
          ),
        if (goal.status == GoalStatus.abandoned)
          Text(
            l10n.goalSetAside,
            style: context.typography.label.copyWith(
              color: context.colors.mutedForeground,
            ),
          ),
        if (goal.milestones.isNotEmpty)
          GoalMilestoneChecklist(
            milestones: goal.milestones,
            onDoneChanged: onMilestoneDone,
          ),
        if (whyItMatters != null)
          LabelledSection(
            label: l10n.fieldWhyItMatters,
            child: Text(
              whyItMatters,
              textDirection: typedTextDirection(whyItMatters),
              style: context.typography.body,
            ),
          ),
      ],
    );
  }
}
