import '../../../../core/result.dart';
import '../entities/skill_detail.dart';
import '../repositories/skill_repository.dart';

final class GetSkill {
  const GetSkill(this._skills);

  final SkillRepository _skills;

  Future<Result<SkillDetail>> call(int id) => _skills.find(id);
}
