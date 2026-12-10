import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import 'goal.dart';

/// How the Goals list is ordered.
enum GoalSort { recentlyUpdated, titleAToZ, targetDate }

/// What the Goals list shows: one status tab, narrowed by search and filters.
final class GoalListQuery {
  const GoalListQuery({
    this.status = GoalStatus.inProgress,
    this.search = '',
    this.favoritesOnly = false,
    this.tags = const {},
    this.sort = GoalSort.recentlyUpdated,
  });

  final GoalStatus status;
  final String search;
  final bool favoritesOnly;
  final Set<String> tags;
  final GoalSort sort;

  bool matches(Goal goal) {
    if (goal.status != status) return false;
    if (favoritesOnly && !goal.isFavorite) return false;
    if (tags.isNotEmpty && !goal.tags.any(tags.contains)) return false;
    final words = search.trim().toLowerCase();
    return words.isEmpty ||
        goal.title.toLowerCase().contains(words) ||
        goal.tags.any((tag) => tag.toLowerCase().contains(words));
  }

  List<Goal> select(List<Goal> goals) =>
      goals.where(matches).toList()..sort(_compare);

  int _compare(Goal a, Goal b) => switch (sort) {
    GoalSort.recentlyUpdated => _byRecentlyUpdated(a, b),
    GoalSort.titleAToZ => _byTitle(a, b),
    GoalSort.targetDate => _byTargetDate(a, b),
  };

  static int _byRecentlyUpdated(Goal a, Goal b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    if (updated != 0) return updated;
    final created = b.createdAt.compareTo(a.createdAt);
    return created != 0 ? created : b.id.compareTo(a.id);
  }

  static int _byUpdatedThenId(Goal a, Goal b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    return updated != 0 ? updated : b.id.compareTo(a.id);
  }

  static int _byTitle(Goal a, Goal b) {
    final title = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    return title != 0 ? title : _byUpdatedThenId(a, b);
  }

  static int _byTargetDate(Goal a, Goal b) {
    final first = a.targetDate;
    final second = b.targetDate;
    if (first == null && second == null) return _byUpdatedThenId(a, b);
    if (first == null) return 1;
    if (second == null) return -1;
    final date = first.compareTo(second);
    return date != 0 ? date : _byUpdatedThenId(a, b);
  }

  /// Goals per status tab; search and filters do not change the counts.
  static Map<GoalStatus, int> countByStatus(List<Goal> goals) => {
    for (final status in GoalStatus.values)
      status: goals.where((goal) => goal.status == status).length,
  };

  /// Every tag used by the goals, once each, in alphabetical order.
  static List<String> tagsOf(List<Goal> goals) =>
      {for (final goal in goals) ...goal.tags}.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  int get activeFilterCount =>
      (favoritesOnly ? 1 : 0) +
      tags.length +
      (sort == GoalSort.recentlyUpdated ? 0 : 1);

  /// Drops favorites, tags and sort; keeps the tab and the search.
  GoalListQuery withoutFilters() =>
      GoalListQuery(status: status, search: search);

  /// Also empties the search.
  GoalListQuery cleared() => GoalListQuery(status: status);

  GoalListQuery copyWith({
    GoalStatus? status,
    String? search,
    bool? favoritesOnly,
    Set<String>? tags,
    GoalSort? sort,
  }) {
    return GoalListQuery(
      status: status ?? this.status,
      search: search ?? this.search,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      tags: tags ?? this.tags,
      sort: sort ?? this.sort,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is GoalListQuery) {
      return status == other.status &&
          search == other.search &&
          favoritesOnly == other.favoritesOnly &&
          sort == other.sort &&
          other.tags.length == tags.length &&
          other.tags.containsAll(tags);
    }
    return false;
  }

  @override
  int get hashCode => Object.hash(
    status,
    search,
    favoritesOnly,
    sort,
    Object.hashAllUnordered(tags),
  );
}
