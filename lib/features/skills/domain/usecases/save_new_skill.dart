import '../../../../core/result.dart';
import '../entities/skill_draft.dart';
import '../repositories/skill_repository.dart';

final class SaveNewSkill {
  const SaveNewSkill(this._skills);

  final SkillRepository _skills;

  Future<Result<int>> call(SkillDraft draft) =>
      _skills.create(draft.resolvedForSave());
}
