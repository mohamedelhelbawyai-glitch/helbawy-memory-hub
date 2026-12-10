import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/goal_milestone.dart';

/// The goal's milestones, ticked or unticked in place.
class GoalMilestoneChecklist extends StatelessWidget {
  const GoalMilestoneChecklist({
    super.key,
    required this.milestones,
    required this.onDoneChanged,
  });

  final List<GoalMilestone> milestones;
  final void Function(int milestoneId, {required bool isDone}) onDoneChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final done = milestones.where((milestone) => milestone.isDone).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s4,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          children: [
            SectionCaption('// ${l10n.fieldMilestones}'),
            SectionCaption(l10n.goalMilestonesDone(done, milestones.length)),
          ],
        ),
        ...milestones.map(
          (milestone) => CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            value: milestone.isDone,
            onChanged: (isDone) =>
                onDoneChanged(milestone.id, isDone: isDone ?? false),
            title: Text(
              milestone.title,
              textDirection: typedTextDirection(milestone.title),
              style: context.typography.body,
            ),
          ),
        ),
      ],
    );
  }
}
