import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_progress.dart';

/// The goal's progress. The slider saves when released; milestones set it
/// instead, and Done or Abandoned goals keep it.
class GoalProgressSection extends StatefulWidget {
  const GoalProgressSection({
    super.key,
    required this.goal,
    required this.onProgressSet,
  });
  final Goal goal;
  final ValueChanged<double> onProgressSet;

  @override
  State<GoalProgressSection> createState() => _GoalProgressSectionState();
}

class _GoalProgressSectionState extends State<GoalProgressSection> {
  static const _steps = GoalProgress.full ~/ GoalProgress.step;

  /// The thumb's place while a finger drags it; otherwise the saved value
  /// shows, so a failed save puts the thumb back.
  double? _dragged;

  double get _value => _dragged ?? widget.goal.progress.toDouble();

  bool get _hasMilestones => widget.goal.milestones.isNotEmpty;
  bool get _canSlide => !_hasMilestones && widget.goal.status.isOpen;

  void _save(double value) {
    setState(() => _dragged = null);
    widget.onProgressSet(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
            Text(
              l10n.goalPercent(_value.round()),
              style: context.typography.title,
            ),
          ],
        ),
        Semantics(
          label: l10n.fieldProgress,
          child: Slider(
            max: GoalProgress.full.toDouble(),
            divisions: _steps,
            value: _value,
            onChanged: _canSlide
                ? (value) => setState(() => _dragged = value)
                : null,
            onChangeEnd: _canSlide ? _save : null,
          ),
        ),
        Text(
          _hasMilestones
              ? l10n.goalProgressByMilestones
              : l10n.goalProgressHelp,
          style: context.typography.caption.copyWith(
            color: context.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}
