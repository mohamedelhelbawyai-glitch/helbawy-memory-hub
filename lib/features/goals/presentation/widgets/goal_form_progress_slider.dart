import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/goal_progress.dart';
import '../bloc/goal_form_bloc.dart';

/// Progress set by hand in steps of 5%, for a goal without milestones.
class GoalFormProgressSlider extends StatelessWidget {
  const GoalFormProgressSlider({super.key, required this.progress});
  final int progress;

  static const _steps = GoalProgress.full ~/ GoalProgress.step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GoalFormBloc>();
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
            SectionCaption('// ${l10n.fieldProgress}'),
            Text(l10n.goalPercent(progress), style: context.typography.title),
          ],
        ),
        Semantics(
          label: l10n.fieldProgress,
          child: Slider(
            max: GoalProgress.full.toDouble(),
            divisions: _steps,
            value: progress.toDouble(),
            onChanged: (value) => bloc.add(GoalFormProgressChangedEvent(value)),
          ),
        ),
        Text(
          l10n.goalProgressHelp,
          style: context.typography.caption.copyWith(
            color: context.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}
