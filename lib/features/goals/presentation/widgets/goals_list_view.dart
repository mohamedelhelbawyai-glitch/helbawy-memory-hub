import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../../../shared/goal_overview/presentation/widgets/goal_status_label.dart';
import '../../../../shared/goal_overview/presentation/widgets/goal_summary_row.dart';
import '../../../../shared/list_query/presentation/widgets/active_filter_chips.dart';
import '../../../../shared/list_query/presentation/widgets/filter_sort_button.dart';
import '../../../../shared/list_query/presentation/widgets/list_no_matches.dart';
import '../../../../shared/list_query/presentation/widgets/list_search_field.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/goal.dart';
import '../bloc/goals_list_cubit.dart';
import 'add_goal_button.dart';
import 'goal_status_tabs.dart';
import 'goal_filter_sort_config.dart';
import 'goals_skeleton.dart';

/// The body of the Goals list for each of its states, with search, filters and
/// sort above the tabs once there are goals.
class GoalsListView extends StatelessWidget {
  const GoalsListView({
    super.key,
    required this.state,
    required this.today,
    required this.onRetry,
    required this.onSelectStatus,
    required this.onToggleFavorite,
  });

  final GoalsListState state;

  /// Today's calendar date, for the due badges.
  final DateTime today;
  final VoidCallback onRetry;
  final ValueChanged<GoalStatus> onSelectStatus;
  final void Function(int id) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      GoalsListInitialState() ||
      GoalsListLoadingState() => const GoalsSkeleton(),
      GoalsListErrorState() => StoredDataError(onRetry: onRetry),
      final GoalsListLoadedState loaded => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          const AddGoalButton(),
          if (!loaded.isEmpty) ..._searchAndFilters(context, loaded),
          GoalStatusTabs(
            selected: loaded.query.status,
            counts: loaded.counts,
            onSelected: onSelectStatus,
          ),
          _body(context, loaded),
        ],
      ),
    };
  }

  List<Widget> _searchAndFilters(
    BuildContext context,
    GoalsListLoadedState loaded,
  ) {
    final cubit = context.read<GoalsListCubit>();
    final config = goalFilterSortConfig(
      AppLocalizations.of(context),
      loaded.goals,
    );
    return [
      ListSearchField(text: loaded.query.search, onChanged: cubit.search),
      FilterSortButton(
        config: config,
        filters: loaded.query.filters,
        tags: loaded.allTags,
        countFor: (filters) =>
            loaded.query.copyWith(filters: filters).select(loaded.goals).length,
        onApplied: cubit.applyFilters,
      ),
      if (loaded.query.activeFilterCount > 0)
        ActiveFilterChips(
          config: config,
          filters: loaded.query.filters,
          onChanged: cubit.applyFilters,
          onClearAll: cubit.clearFilters,
        ),
    ];
  }

  /// An empty tab wins over No matches, even with a search or filters (D10).
  Widget _body(BuildContext context, GoalsListLoadedState loaded) {
    if (loaded.isEmpty) return const _NoGoals();
    if (loaded.isTabEmpty) return _EmptyTab(status: loaded.query.status);
    if (loaded.shown.isEmpty) {
      return ListNoMatches(onClearAll: context.read<GoalsListCubit>().clearAll);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [for (final goal in loaded.shown) _row(context, goal)],
    );
  }

  Widget _row(BuildContext context, Goal goal) {
    return GoalSummaryRow(
      key: ValueKey(goal.id),
      summary: goal.summary,
      today: today,
      onTap: () => context.go(AppRoutes.goal(goal.id)),
      onToggleFavorite: () => onToggleFavorite(goal.id),
    );
  }
}

class _NoGoals extends StatelessWidget {
  const _NoGoals();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.inbox,
      command: r'$ ls goals/ → 0',
      title: l10n.goalsEmptyTitle,
      description: l10n.goalsEmptyBody,
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.status});

  final GoalStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.inbox,
      title: l10n.goalsTabSummary(goalStatusLabel(l10n, status), 0),
      description: l10n.goalsEmptyBody,
    );
  }
}
