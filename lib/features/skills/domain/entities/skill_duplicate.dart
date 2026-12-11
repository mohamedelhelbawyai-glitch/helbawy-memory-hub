import 'skill.dart';
import 'skill_text.dart';

/// Whether a name is already used by another visible skill.
sealed class DuplicateCheck {
  const DuplicateCheck();
}

final class NoDuplicate extends DuplicateCheck {
  const NoDuplicate();

  @override
  bool operator ==(Object other) => other is NoDuplicate;

  @override
  int get hashCode => (NoDuplicate).hashCode;
}

/// The name is used by the skill [skillId].
final class DuplicateOf extends DuplicateCheck {
  const DuplicateOf(this.skillId);

  final int skillId;

  @override
  bool operator ==(Object other) =>
      other is DuplicateOf && other.skillId == skillId;

  @override
  int get hashCode => skillId.hashCode;
}

abstract final class SkillDuplicates {
  /// The skill among [visible], other than [excludingId], whose name matches
  /// [name] ignoring case and outer spaces. When several match, the most
  /// recently updated one wins, then the higher id.
  static DuplicateCheck find(
    String name,
    List<Skill> visible, {
    int? excludingId,
  }) {
    final key = keyOf(name);
    final matches = visible.where(
      (skill) => skill.id != excludingId && keyOf(skill.name) == key,
    );
    if (matches.isEmpty) return const NoDuplicate();
    return DuplicateOf(Skill.newestOf(matches).id);
  }
}
