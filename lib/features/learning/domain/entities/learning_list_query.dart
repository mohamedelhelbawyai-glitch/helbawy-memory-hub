import 'learning_priority.dart';
import 'learning_stage.dart';
import 'learning_text.dart';
import 'learning_title_order.dart';
import 'learning_topic.dart';

/// How topics inside a stage tab are ordered.
enum LearningSort {
  priorityThenReviewDate,
  reviewDate,
  titleAToZ,
  recentlyUpdated,
}

/// A tag the list can be filtered by: case variants share one [key].
final class LearningTagOption {
  const LearningTagOption({required this.key, required this.label});

  /// Trimmed and lower-cased, as [keyOf] gives it.
  final String key;

  /// The spelling shown.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is LearningTagOption && other.key == key && other.label == label;

  @override
  int get hashCode => Object.hash(key, label);
}

/// What the To learn list shows: one stage tab, narrowed by filters and a sort.
final class LearningListQuery {
  const LearningListQuery({
    this.stage = LearningStage.toLearn,
    this.priorities = const {},
    this.favoritesOnly = false,
    this.tags = const {},
    this.sort = LearningSort.priorityThenReviewDate,
  });

  final LearningStage stage;

  /// Empty means any priority.
  final Set<LearningPriority> priorities;
  final bool favoritesOnly;

  /// Tag keys; empty means any tags.
  final Set<String> tags;
  final LearningSort sort;

  /// Tab-independent filter predicate: AND across groups, OR within groups.
  bool matchesFilters(LearningTopic topic) {
    if (priorities.isNotEmpty && !priorities.contains(topic.priority)) {
      return false;
    }
    if (favoritesOnly && !topic.isFavorite) return false;
    return tags.isEmpty || topic.tags.any((tag) => tags.contains(keyOf(tag)));
  }

  bool matches(LearningTopic topic) =>
      topic.stage == stage && matchesFilters(topic);

  List<LearningTopic> select(
    List<LearningTopic> topics,
    LearningTitleOrder order,
  ) => topics.where(matches).toList()..sort((a, b) => _compare(a, b, order));

  int matchCount(List<LearningTopic> topics) => topics.where(matches).length;

  /// Topics per stage tab, ignoring filters. Every stage is present.
  static Map<LearningStage, int> countByStage(List<LearningTopic> topics) => {
    for (final stage in LearningStage.values)
      stage: topics.where((topic) => topic.stage == stage).length,
  };

  /// One option per tag used by [topics], spelled as on the most recently
  /// updated topic (ties: higher id) that uses it, ordered for [order].
  static List<LearningTagOption> tagOptionsOf(
    List<LearningTopic> topics,
    LearningTitleOrder order,
  ) {
    final labels = <String, String>{};
    for (final topic in [...topics]..sort(_byUpdatedThenId)) {
      for (final tag in topic.tags) {
        labels.putIfAbsent(keyOf(tag), () => tag);
      }
    }
    return [
      for (final MapEntry(:key, :value) in labels.entries)
        LearningTagOption(key: key, label: value),
    ]..sort((a, b) => order.compare(a.label, b.label));
  }

  int get activeCount =>
      priorities.length +
      tags.length +
      (favoritesOnly ? 1 : 0) +
      (sort == LearningSort.priorityThenReviewDate ? 0 : 1);

  /// Keeps the selected stage and resets filters and sort to their defaults.
  LearningListQuery cleared() => LearningListQuery(stage: stage);

  LearningListQuery withoutPriority(LearningPriority priority) =>
      copyWith(priorities: {...priorities}..remove(priority));

  LearningListQuery withoutTag(String tagKey) =>
      copyWith(tags: {...tags}..remove(tagKey));

  LearningListQuery withoutFavoritesOnly() => copyWith(favoritesOnly: false);

  LearningListQuery withDefaultSort() =>
      copyWith(sort: LearningSort.priorityThenReviewDate);

  LearningListQuery copyWith({
    LearningStage? stage,
    Set<LearningPriority>? priorities,
    bool? favoritesOnly,
    Set<String>? tags,
    LearningSort? sort,
  }) => LearningListQuery(
    stage: stage ?? this.stage,
    priorities: priorities ?? this.priorities,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    tags: tags ?? this.tags,
    sort: sort ?? this.sort,
  );

  int _compare(LearningTopic a, LearningTopic b, LearningTitleOrder order) =>
      switch (sort) {
        LearningSort.priorityThenReviewDate => _byPriorityThenReviewDate(a, b),
        LearningSort.reviewDate => _byReviewDate(a, b),
        LearningSort.titleAToZ => _byTitle(a, b, order),
        LearningSort.recentlyUpdated => _byUpdatedThenId(a, b),
      };

  static int _byPriorityThenReviewDate(LearningTopic a, LearningTopic b) {
    final byPriority = a.priority.sortRank.compareTo(b.priority.sortRank);
    if (byPriority != 0) return byPriority;
    final byDate = _compareReviewOn(a.reviewOn, b.reviewOn);
    return byDate != 0 ? byDate : _byUpdatedThenId(a, b);
  }

  static int _byReviewDate(LearningTopic a, LearningTopic b) {
    final byDate = _compareReviewOn(a.reviewOn, b.reviewOn);
    if (byDate != 0) return byDate;
    final byPriority = a.priority.sortRank.compareTo(b.priority.sortRank);
    return byPriority != 0 ? byPriority : _byUpdatedThenId(a, b);
  }

  static int _byTitle(
    LearningTopic a,
    LearningTopic b,
    LearningTitleOrder order,
  ) {
    final byTitle = order.compare(a.title, b.title);
    return byTitle != 0 ? byTitle : _byUpdatedThenId(a, b);
  }

  static int _compareReviewOn(DateTime? first, DateTime? second) {
    if (first == null && second == null) return 0;
    if (first == null) return 1;
    if (second == null) return -1;
    return first.compareTo(second);
  }

  static int _byUpdatedThenId(LearningTopic a, LearningTopic b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    return updated != 0 ? updated : b.id.compareTo(a.id);
  }

  @override
  bool operator ==(Object other) =>
      other is LearningListQuery &&
      other.stage == stage &&
      other.favoritesOnly == favoritesOnly &&
      other.sort == sort &&
      other.priorities.length == priorities.length &&
      other.priorities.containsAll(priorities) &&
      other.tags.length == tags.length &&
      other.tags.containsAll(tags);

  @override
  int get hashCode => Object.hash(
    stage,
    favoritesOnly,
    sort,
    Object.hashAllUnordered(priorities),
    Object.hashAllUnordered(tags),
  );
}
