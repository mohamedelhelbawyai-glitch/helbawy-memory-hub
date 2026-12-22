import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../../../shared/list_query/domain/entities/list_filters.dart';
import '../../../../shared/list_query/domain/entities/list_ordering.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import 'goal.dart';

/// What the Goals list shows: one status tab, narrowed by search and filters.
final class GoalListQuery {
  const GoalListQuery({
    this.status = GoalStatus.inProgress,
    this.search = '',
    this.filters = const ListFilters(),
  });

  final GoalStatus status;
  final String search;

  /// Favorites, tags, areas (the goal's own field) and the sort.
  final ListFilters filters;

  bool get favoritesOnly => filters.favoritesOnly;
  Set<String> get tags => filters.tags;
  Set<String> get areas => filters.own;
  ListSort? get sort => filters.sort;

  bool matches(Goal goal) {
    if (goal.status != status) return false;
    if (favoritesOnly && !goal.isFavorite) return false;
    if (tags.isNotEmpty && !goal.tags.any(tags.contains)) return false;
    if (areas.isNotEmpty && !_inAreas(goal)) return false;
    final words = search.trim().toLowerCase();
    return words.isEmpty ||
        goal.title.toLowerCase().contains(words) ||
        goal.tags.any((tag) => tag.toLowerCase().contains(words));
  }

  bool _inAreas(Goal goal) {
    final area = goal.area?.toLowerCase();
    return area != null && areas.any((chosen) => chosen.toLowerCase() == area);
  }

  List<Goal> select(List<Goal> goals) =>
      goals.where(matches).toList()..sort(_compare);

  int _compare(Goal a, Goal b) {
    final order = sort ?? ListSort.recentlyUpdated;
    final primary = switch (order.field) {
      SortField.title => ListOrdering.byTitle(
        a.title,
        b.title,
        order.direction,
      ),
      SortField.created => ListOrdering.byTime(
        a.createdAt,
        b.createdAt,
        order.direction,
      ),
      SortField.updated => ListOrdering.byTime(
        a.updatedAt,
        b.updatedAt,
        order.direction,
      ),
      SortField.date => ListOrdering.byOptionalDate(
        a.targetDate,
        b.targetDate,
        order.direction,
      ),
    };
    return primary != 0 ? primary : _tieBreak(a, b);
  }

  /// Newest updated, then newest created, then highest id, whatever the
  /// direction (D11).
  static int _tieBreak(Goal a, Goal b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    if (updated != 0) return updated;
    final created = b.createdAt.compareTo(a.createdAt);
    return created != 0 ? created : b.id.compareTo(a.id);
  }

  /// Goals per status tab; search and filters do not change the counts.
  static Map<GoalStatus, int> countByStatus(List<Goal> goals) => {
    for (final status in GoalStatus.values)
      status: goals.where((goal) => goal.status == status).length,
  };

  /// Every tag used by the goals, once each, in alphabetical order.
  static List<String> tagsOf(List<Goal> goals) =>
      _sortedUnique([for (final goal in goals) ...goal.tags]);

  /// Every area used by the goals, once each, in alphabetical order.
  static List<String> areasOf(List<Goal> goals) => _sortedUnique([
    for (final goal in goals)
      if (goal.area case final area? when area.trim().isNotEmpty) area,
  ]);

  static List<String> _sortedUnique(Iterable<String> values) =>
      {...values}.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  int get activeFilterCount => filters.activeCount;

  /// Drops favorites, tags, areas and sort; keeps the tab and the search.
  GoalListQuery withoutFilters() =>
      GoalListQuery(status: status, search: search);

  /// Also empties the search.
  GoalListQuery cleared() => GoalListQuery(status: status);

  GoalListQuery copyWith({
    GoalStatus? status,
    String? search,
    ListFilters? filters,
  }) => GoalListQuery(
    status: status ?? this.status,
    search: search ?? this.search,
    filters: filters ?? this.filters,
  );

  @override
  bool operator ==(Object other) =>
      other is GoalListQuery &&
      status == other.status &&
      search == other.search &&
      filters == other.filters;

  @override
  int get hashCode => Object.hash(status, search, filters);
}
