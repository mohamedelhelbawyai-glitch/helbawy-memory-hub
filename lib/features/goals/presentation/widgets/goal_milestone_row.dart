import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/goal_milestone_draft.dart';

/// One milestone in the form: drag handle, done box, title, move and remove.
/// When the title would be too narrow beside the controls, it takes its own
/// line under them.
class GoalMilestoneRow extends StatefulWidget {
  const GoalMilestoneRow({
    super.key,
    required this.milestone,
    required this.index,
    required this.isLast,
    required this.onDoneChanged,
    required this.onTitleChanged,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onRemove,
  });

  final GoalMilestoneDraft milestone;

  /// Its place in the list; the first cannot move up.
  final int index;

  /// The last cannot move down.
  final bool isLast;
  final ValueChanged<bool> onDoneChanged;
  final ValueChanged<String> onTitleChanged;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onRemove;

  @override
  State<GoalMilestoneRow> createState() => _GoalMilestoneRowState();
}

class _GoalMilestoneRowState extends State<GoalMilestoneRow> {
  /// The title needs this many touch targets of width beside the controls.
  static const _titleTouchTargets = 2;

  late final _title = TextEditingController(text: widget.milestone.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final leading = [
      ReorderableDragStartListener(
        index: widget.index,
        child: const SizedBox.square(
          dimension: AppSizes.touchTarget,
          child: Center(child: AppIcon(AppAssetsIcons.gripVertical)),
        ),
      ),
      Checkbox(
        value: widget.milestone.isDone,
        onChanged: (isDone) => widget.onDoneChanged(isDone ?? false),
      ),
    ];

    final trailing = [
      _RowButton(
        tooltip: l10n.goalMilestoneMoveUp,
        iconPath: AppAssetsIcons.chevronUp,
        onPressed: widget.index == 0 ? null : widget.onMoveUp,
      ),
      _RowButton(
        tooltip: l10n.goalMilestoneMoveDown,
        iconPath: AppAssetsIcons.chevronDown,
        onPressed: widget.isLast ? null : widget.onMoveDown,
      ),
      _RowButton(
        tooltip: l10n.goalMilestoneRemove,
        iconPath: AppAssetsIcons.x,
        onPressed: widget.onRemove,
      ),
    ];

    final title = TextField(
      controller: _title,
      textDirection: typedTextDirection(_title.text),
      decoration: InputDecoration(hintText: l10n.goalMilestoneHint),
      onChanged: widget.onTitleChanged,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final controlsWidth =
            AppSizes.touchTarget * (leading.length + trailing.length);
        final titleWidth = MediaQuery.textScalerOf(context)
            .scale(AppSizes.touchTarget * _titleTouchTargets);
        if (constraints.maxWidth - controlsWidth >= titleWidth) {
          return Row(
            children: [
              ...leading,
              Expanded(child: title),
              ...trailing,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [...leading, const Spacer(), ...trailing]),
            title,
          ],
        );
      },
    );
  }
}

class _RowButton extends StatelessWidget {
  const _RowButton({
    required this.tooltip,
    required this.iconPath,
    required this.onPressed,
  });

  final String tooltip;
  final String iconPath;

  /// Null when the button does nothing here.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      constraints: const BoxConstraints(
        minWidth: AppSizes.touchTarget,
        minHeight: AppSizes.touchTarget,
      ),
      icon: AppIcon(iconPath),
    );
  }
}
