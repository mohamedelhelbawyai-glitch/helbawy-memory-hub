/// Narrow mirror of a skill's level for areas outside Skills.
enum SkillReferenceLevel { beginner, intermediate, advanced }

/// What another area needs to show a linked skill: never its notes,
/// years, last-used date, tags, or linked certificates.
final class SkillReference {
  const SkillReference({
    required this.id,
    required this.name,
    required this.level,
  });

  final int id;
  final String name;
  final SkillReferenceLevel level;

  @override
  bool operator ==(Object other) =>
      other is SkillReference &&
      other.id == id &&
      other.name == name &&
      other.level == level;

  @override
  int get hashCode => Object.hash(id, name, level);
}
