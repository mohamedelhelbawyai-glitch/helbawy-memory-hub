import '../../../../core/result.dart';
import '../entities/skill_draft.dart';
import '../repositories/skill_repository.dart';

final class UpdateSkill {
  const UpdateSkill(this._skills);

  final SkillRepository _skills;

  /// Saves [draft] over the skill, removing only the links the owner removed since [opening].
  Future<Result<void>> call(
    int id,
    SkillDraft draft, {
    required SkillDraft opening,
  }) => _skills.update(
    id,
    draft.resolvedForSave(),
    unlinked: draft.unlinkedSince(opening),
  );
}
