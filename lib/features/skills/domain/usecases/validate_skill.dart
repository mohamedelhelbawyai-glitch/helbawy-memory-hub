import '../entities/skill_draft.dart';

enum SkillError { nameRequired }

/// Checks that a skill draft can be saved: it needs a name.
final class ValidateSkill {
  const ValidateSkill();

  Set<SkillError> call(SkillDraft draft) => {
    if (draft.name.trim().isEmpty) SkillError.nameRequired,
  };
}
