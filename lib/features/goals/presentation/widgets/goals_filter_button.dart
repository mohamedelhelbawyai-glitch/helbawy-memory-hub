import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_list_query.dart';
import '../bloc/goals_list_cubit.dart';
import 'goals_filter_sheet.dart';

/// Opens the filter and sort sheet and shows how many filters are on.
class GoalsFilterButton extends StatelessWidget {
  const GoalsFilterButton({
    super.key,
    required this.goals,
    required this.query,
  });

  /// Every visible goal, for the tags and the "Show N" count.
  final List<Goal> goals;
  final GoalListQuery query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = query.activeFilterCount;
    return OutlinedButton.icon(
      onPressed: () => _choose(context),
      icon: const AppIcon(AppAssetsIcons.listFilter),
      label: Text(
        count > 0 ? l10n.listFilterSortCount(count) : l10n.listFilterSort,
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final cubit = context.read<GoalsListCubit>();
    final chosen = await showGoalsFilterSheet(
      context,
      goals: goals,
      query: query,
    );
    if (chosen != null && context.mounted && !cubit.isClosed) {
      cubit.applyQuery(chosen);
    }
  }
}
