import 'name_order.dart';
import 'skill.dart';
import 'skill_text.dart';

/// Skills that share a category, in list order.
final class SkillGroup {
  const SkillGroup({required this.category, required this.skills});

  /// The heading spelling; null for skills without a category.
  final String? category;
  final List<Skill> skills;

  /// Groups [skills] by category key. Each heading is the trimmed category of
  /// the group's most recently updated skill; groups follow [order] with the
  /// skills without a category last, and skills inside follow [inGroup].
  static List<SkillGroup> byCategory(
    List<Skill> skills, {
    required NameOrder order,
    required Comparator<Skill> inGroup,
  }) {
    final byKey = <String, List<Skill>>{};
    for (final skill in skills) {
      (byKey[keyOf(skill.category ?? '')] ??= []).add(skill);
    }
    final uncategorized = byKey.remove('');
    final groups = [
      for (final members in byKey.values)
        SkillGroup(
          category: Skill.newestOf(members).category!.trim(),
          skills: members..sort(inGroup),
        ),
    ]..sort((a, b) => order.compare(a.category!, b.category!));
    return [
      ...groups,
      if (uncategorized != null)
        SkillGroup(category: null, skills: uncategorized..sort(inGroup)),
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is SkillGroup &&
      other.category == category &&
      other.skills.length == skills.length &&
      other.skills.indexed.every((entry) => skills[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(category, Object.hashAll(skills));
}
