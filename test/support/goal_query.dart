import 'package:my_hub/features/goals/domain/entities/goal_list_query.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';

const sortTitleAToZ = ListSort(SortField.title, SortDirection.ascending);
const sortTargetDate = ListSort(SortField.date, SortDirection.ascending);

/// A Goals query written with the filters spelled out.
GoalListQuery goalQuery({
  GoalStatus status = GoalStatus.inProgress,
  String search = '',
  bool favoritesOnly = false,
  Set<String> tags = const {},
  Set<String> areas = const {},
  ListSort? sort,
}) => GoalListQuery(
  status: status,
  search: search,
  filters: ListFilters(
    favoritesOnly: favoritesOnly,
    tags: tags,
    own: areas,
    sort: sort,
  ),
);
