import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/goal_draft.dart';
import '../bloc/goal_form_bloc.dart';
import 'goal_milestone_row.dart';

/// The milestones of the form: add, tick, name, reorder and remove them.
class GoalMilestonesEditor extends StatelessWidget {
  const GoalMilestonesEditor({super.key, required this.draft});

  final GoalDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GoalFormBloc>();
    final milestones = draft.milestones;
    final note = context.typography.bodySmall.copyWith(
      color: context.colors.mutedForeground,
    );

    return FormFieldLabel(
      label: l10n.fieldMilestones,
      isOptional: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          if (milestones.isEmpty)
            Text(l10n.goalMilestonesEmpty, style: note)
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: milestones.length,
              onReorderItem: (from, to) =>
                  bloc.add(GoalFormMilestoneMovedEvent(from: from, to: to)),
              itemBuilder: (context, index) {
                final milestone = milestones[index];
                return GoalMilestoneRow(
                  key: ValueKey(milestone.key),
                  milestone: milestone,
                  index: index,
                  isLast: index == milestones.length - 1,
                  onDoneChanged: (isDone) => bloc.add(
                    GoalFormMilestoneDoneChangedEvent(
                      milestone.key,
                      isDone: isDone,
                    ),
                  ),
                  onTitleChanged: (title) => bloc.add(
                    GoalFormMilestoneTitleChangedEvent(milestone.key, title),
                  ),
                  onMoveUp: () => bloc.add(
                    GoalFormMilestoneMovedEvent(from: index, to: index - 1),
                  ),
                  onMoveDown: () => bloc.add(
                    GoalFormMilestoneMovedEvent(from: index, to: index + 1),
                  ),
                  onRemove: () =>
                      bloc.add(GoalFormMilestoneRemovedEvent(milestone.key)),
                );
              },
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () => bloc.add(const GoalFormMilestoneAddedEvent()),
              icon: const AppIcon(AppAssetsIcons.plus),
              label: Text(l10n.goalMilestoneAdd),
            ),
          ),
          if (draft.hasMilestones) Text(_summaryOf(l10n), style: note),
        ],
      ),
    );
  }

  /// "n / m done · Progress p%", counting only milestones with a title.
  String _summaryOf(AppLocalizations l10n) {
    final counted = draft.countedMilestones;
    final done = counted.where((milestone) => milestone.isDone).length;
    return l10n.goalMilestonesSummary(done, counted.length, draft.progress);
  }
}
