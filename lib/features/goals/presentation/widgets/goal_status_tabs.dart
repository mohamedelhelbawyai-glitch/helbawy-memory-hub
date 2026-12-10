import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../../../shared/goal_overview/presentation/widgets/goal_status_label.dart';
import '../../../../utils/style/app_dimensions.dart';

/// One tab per status, in [GoalStatus.values] order, each with its count.
class GoalStatusTabs extends StatefulWidget {
  const GoalStatusTabs({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  final GoalStatus selected;
  final Map<GoalStatus, int> counts;
  final ValueChanged<GoalStatus> onSelected;

  @override
  State<GoalStatusTabs> createState() => _GoalStatusTabsState();
}

class _GoalStatusTabsState extends State<GoalStatusTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    length: GoalStatus.values.length,
    vsync: this,
    initialIndex: widget.selected.index,
  );

  @override
  void didUpdateWidget(GoalStatusTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      _controller.animateTo(widget.selected.index);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TabBar(
      controller: _controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      onTap: (index) => widget.onSelected(GoalStatus.values[index]),
      tabs: [
        for (final status in GoalStatus.values)
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s8,
              children: [
                Text(goalStatusLabel(l10n, status)),
                Text('${widget.counts[status] ?? 0}'),
              ],
            ),
          ),
      ],
    );
  }
}
