import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import '../../../../shared/list_query/presentation/widgets/filter_sort_config.dart';
import '../../../../shared/list_query/presentation/widgets/sort_field_label.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_list_query.dart';

/// What "Filter and sort" offers on the Goals list: every sort field, the
/// target date as the goal's own date, and the areas in use.
FilterSortConfig goalFilterSortConfig(
  AppLocalizations l10n,
  List<Goal> goals,
) => FilterSortConfig(
  sortFields: SortField.values,
  fieldLabel: (field) =>
      sortFieldLabel(l10n, field, dateLabel: l10n.fieldTargetDate),
  ownLabel: l10n.fieldArea,
  ownOptions: [
    for (final area in GoalListQuery.areasOf(goals)) FilterOption(area, area),
  ],
);
