import 'name_order.dart';
import 'skill.dart';
import 'skill_groups.dart';
import 'skill_level.dart';
import 'skill_text.dart';

/// How skills are ordered inside a category.
enum SkillSort { nameAToZ, lastUsed }

/// A tag the list can be filtered by: case variants share one [key].
final class SkillTagOption {
  const SkillTagOption({required this.key, required this.label});

  /// Trimmed and lower-cased, as [keyOf] gives it.
  final String key;

  /// The spelling shown.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is SkillTagOption && other.key == key && other.label == label;

  @override
  int get hashCode => Object.hash(key, label);
}

/// What the Skills list shows: filters that all must hold, and a sort.
final class SkillListQuery {
  const SkillListQuery({
    this.levels = const {},
    this.favoritesOnly = false,
    this.tags = const {},
    this.sort = SkillSort.nameAToZ,
  });

  /// Empty means any level.
  final Set<SkillLevel> levels;
  final bool favoritesOnly;

  /// Tag keys; empty means any tags.
  final Set<String> tags;
  final SkillSort sort;

  bool matches(Skill skill) {
    if (levels.isNotEmpty && !levels.contains(skill.level)) return false;
    if (favoritesOnly && !skill.isFavorite) return false;
    return tags.isEmpty || skill.tags.any((tag) => tags.contains(keyOf(tag)));
  }

  int matchCount(List<Skill> skills) => skills.where(matches).length;

  /// The matching skills by category, ordered for [order].
  List<SkillGroup> groupsOf(List<Skill> skills, NameOrder order) =>
      SkillGroup.byCategory(
        skills.where(matches).toList(),
        order: order,
        inGroup: switch (sort) {
          SkillSort.nameAToZ => (a, b) => _byName(a, b, order),
          SkillSort.lastUsed => (a, b) => _byLastUsed(a, b, order),
        },
      );

  static int _byName(Skill a, Skill b, NameOrder order) {
    final byName = order.compare(a.name, b.name);
    return byName != 0 ? byName : Skill.newestFirst(a, b);
  }

  static int _byLastUsed(Skill a, Skill b, NameOrder order) {
    final first = a.lastUsed;
    final second = b.lastUsed;
    if (first == second) return _byName(a, b, order);
    if (first == null) return 1;
    if (second == null) return -1;
    return second.compareTo(first);
  }

  /// One option per tag used by [skills], spelled as on the most recently
  /// updated skill that uses it, ordered for [order].
  static List<SkillTagOption> tagOptionsOf(
    List<Skill> skills,
    NameOrder order,
  ) {
    final labels = <String, String>{};
    for (final skill in [...skills]..sort(Skill.newestFirst)) {
      for (final tag in skill.tags) {
        labels.putIfAbsent(keyOf(tag), () => tag);
      }
    }
    return [
      for (final MapEntry(:key, :value) in labels.entries)
        SkillTagOption(key: key, label: value),
    ]..sort((a, b) => order.compare(a.label, b.label));
  }

  int get activeCount =>
      levels.length +
      tags.length +
      (favoritesOnly ? 1 : 0) +
      (sort == SkillSort.nameAToZ ? 0 : 1);

  SkillListQuery cleared() => const SkillListQuery();

  SkillListQuery withoutLevel(SkillLevel level) =>
      copyWith(levels: {...levels}..remove(level));

  SkillListQuery withoutTag(String tagKey) =>
      copyWith(tags: {...tags}..remove(tagKey));

  SkillListQuery withoutFavoritesOnly() => copyWith(favoritesOnly: false);

  SkillListQuery withDefaultSort() => copyWith(sort: SkillSort.nameAToZ);

  SkillListQuery copyWith({
    Set<SkillLevel>? levels,
    bool? favoritesOnly,
    Set<String>? tags,
    SkillSort? sort,
  }) => SkillListQuery(
    levels: levels ?? this.levels,
    favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    tags: tags ?? this.tags,
    sort: sort ?? this.sort,
  );

  @override
  bool operator ==(Object other) =>
      other is SkillListQuery &&
      other.favoritesOnly == favoritesOnly &&
      other.sort == sort &&
      other.levels.length == levels.length &&
      other.levels.containsAll(levels) &&
      other.tags.length == tags.length &&
      other.tags.containsAll(tags);

  @override
  int get hashCode => Object.hash(
    favoritesOnly,
    sort,
    Object.hashAllUnordered(levels),
    Object.hashAllUnordered(tags),
  );
}
