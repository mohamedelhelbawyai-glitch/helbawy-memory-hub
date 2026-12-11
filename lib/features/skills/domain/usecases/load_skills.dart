import '../../../../core/result.dart';
import '../entities/skill.dart';
import '../repositories/skill_repository.dart';

final class LoadSkills {
  const LoadSkills(this._skills);

  final SkillRepository _skills;

  Future<Result<List<Skill>>> call() => _skills.list();
}
