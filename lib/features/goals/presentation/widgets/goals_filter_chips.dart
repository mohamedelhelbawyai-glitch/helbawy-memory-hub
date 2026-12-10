import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/goal_list_query.dart';
import '../bloc/goals_list_cubit.dart';
import 'goal_sort_label.dart';

/// The active filters and sort, each removable, and "Clear all", which keeps
/// the search.
class GoalsFilterChips extends StatelessWidget {
  const GoalsFilterChips({super.key, required this.query});

  final GoalListQuery query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<GoalsListCubit>();
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (query.favoritesOnly)
          _FilterChip(
            label: l10n.listFavoritesOnly,
            onRemoved: cubit.removeFavoritesOnly,
          ),
        for (final tag in query.tags)
          _FilterChip(label: '#$tag', onRemoved: () => cubit.removeTag(tag)),
        if (query.sort != GoalSort.recentlyUpdated)
          _FilterChip(
            label: l10n.listSortChip(goalSortLabel(l10n, query.sort)),
            onRemoved: cubit.resetSort,
          ),
        TextButton(
          onPressed: cubit.clearFilters,
          child: Text(l10n.listClearAll),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onRemoved});

  final String label;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label, textDirection: typedTextDirection(label)),
      onDeleted: onRemoved,
      deleteButtonTooltipMessage: AppLocalizations.of(context).listRemoveFilter,
    );
  }
}
