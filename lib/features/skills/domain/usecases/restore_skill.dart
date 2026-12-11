import '../../../../core/result.dart';
import '../repositories/skill_repository.dart';

final class RestoreSkill {
  const RestoreSkill(this._skills);

  final SkillRepository _skills;

  Future<Result<void>> call(int id) => _skills.restore(id);
}
