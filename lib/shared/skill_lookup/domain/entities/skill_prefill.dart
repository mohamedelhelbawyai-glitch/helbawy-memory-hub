/// Initial values passed into Skills' New Skill form when creating a skill
/// from another area. Level always defaults to Beginner.
final class SkillPrefill {
  const SkillPrefill({required this.name, this.notes = ''});

  final String name;
  final String notes;

  @override
  bool operator ==(Object other) =>
      other is SkillPrefill && other.name == name && other.notes == notes;

  @override
  int get hashCode => Object.hash(name, notes);
}
