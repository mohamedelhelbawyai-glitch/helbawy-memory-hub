import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/learning_stage.dart';
import 'learning_labels.dart';

/// One tab per stage, in [LearningStage.values] order, each with its count.
class LearningStageTabs extends StatefulWidget {
  const LearningStageTabs({
    super.key,
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  final LearningStage selected;
  final Map<LearningStage, int> counts;
  final ValueChanged<LearningStage> onSelected;

  @override
  State<LearningStageTabs> createState() => _LearningStageTabsState();
}

class _LearningStageTabsState extends State<LearningStageTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    length: LearningStage.values.length,
    vsync: this,
    initialIndex: widget.selected.index,
  );

  @override
  void didUpdateWidget(LearningStageTabs oldWidget) {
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
      onTap: (index) => widget.onSelected(LearningStage.values[index]),
      tabs: [
        for (final stage in LearningStage.values)
          Tab(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s8,
              children: [
                Text(learningStageLabel(l10n, stage)),
                Text('${widget.counts[stage] ?? 0}'),
              ],
            ),
          ),
      ],
    );
  }
}
